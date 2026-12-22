import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../data/bulk_import.dart';
import '../data/mock_data.dart';
import '../data/session_store.dart';
import '../models/admin_nav.dart';
import '../models/admin_snapshot.dart';
import '../models/models.dart';

/// Shown when the write reached the server and the following reload did not.
const savedNeedsRefreshMessage = 'Saved, but the list could not be refreshed.';

class AppModel extends ChangeNotifier {
  AppModel({SessionStore? sessions, AdminApi? api})
    : _sessions = sessions,
      _api = api ?? AdminApi(),
      restoring = sessions != null,
      announcements = MockData.announcements(),
      holidays = MockData.holidays(),
      calls = MockData.calls(),
      leads = MockData.leads(),
      tasks = MockData.tasks(),
      projects = MockData.projects();

  final SessionStore? _sessions;
  final AdminApi _api;
  String? _access;

  ThemeMode themeMode = ThemeMode.light;
  bool compactView = false;
  int autoRefreshSeconds = 30;
  bool notificationsEnabled = false;
  bool loggedIn = false;
  bool restoring;
  bool sessionHeld = false;
  String? restoreError;
  bool isAdmin = false;
  bool bannerVisible = true;
  int unreadNotifications = 5;
  AppSection section = AppSection.dashboard;
  String adminDestinationId = AdminNav.home.id;
  String staffDestinationId = 'my-work';
  String? openProjectId;
  AdminSnapshot? adminSnapshot;
  AdminSnapshot? staffSnapshot;

  String firstName = 'Sai';
  String lastName = 'Prasad Singampalli';
  String userId = '';
  String password = 'welcome123';

  /// All-time call snapshot from the dashboard spec. The calls screen is today's book.
  int totalCalls = 48;
  int answeredCalls = 31;
  int pendingCalls = 9;
  int missedCalls = 8;

  final List<Announcement> announcements;
  final List<Holiday> holidays;
  final List<LeaveRequest> leaves = [];
  final List<CallRecord> calls;
  final List<Lead> leads;
  final List<TaskItem> tasks;
  final List<Project> projects;

  int _sequence = 100;

  String get fullName =>
      isAdmin ? 'Eswari connects' : '$firstName $lastName'.trim();
  String get roleLabel {
    if (isAdmin) return 'Admin';
    final role = staffSnapshot?.accountRole ?? '';
    final company = staffSnapshot?.companyName ?? '';
    if (role.isEmpty) return company.isEmpty ? 'Employee' : company;
    if (company.isEmpty) return role;
    return '$role · $company';
  }

  bool get darkMode => themeMode == ThemeMode.dark;

  int get newLeads => leads.where((lead) => lead.stage == 'New').length;
  int get demoDoneLeads =>
      leads.where((lead) => lead.stage == 'Demo done').length;
  int get presentationLeads =>
      leads.where((lead) => lead.stage == 'Presentation').length;

  void signIn({
    required bool admin,
    required String userId,
    required String password,
  }) {
    isAdmin = admin;
    this.userId = userId;
    this.password = password;
    loggedIn = true;
    section = AppSection.dashboard;
    adminDestinationId = AdminNav.home.id;
    staffDestinationId = 'my-work';
    openProjectId = null;
    notifyListeners();
  }

  /// Loads the live admin console and keeps the session on this device.
  Future<String?> signInAdmin({
    required String email,
    required String password,
    AdminApi? api,
  }) async {
    final client = api ?? _api;
    try {
      final tokens = await client.openSession(email: email, password: password);
      final snapshot = await client.loadAdmin(
        access: tokens.access,
        login: tokens.login,
      );
      _access = tokens.access;
      await _remember(tokens: tokens, admin: true, userId: email);
      _enterLive(
        snapshot: snapshot,
        admin: true,
        userId: email,
        password: password,
      );
      return null;
    } on AdminApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Sign-in could not finish. Try again.';
    }
  }

  /// Loads the employee feeds with GET requests only and keeps the session.
  Future<String?> signInStaff({
    required String userId,
    required String password,
    AdminApi? api,
  }) async {
    final client = api ?? _api;
    try {
      final tokens = await client.openSession(
        email: userId,
        password: password,
      );
      final snapshot = await client.loadStaffFeeds(
        access: tokens.access,
        login: tokens.login,
      );
      _access = tokens.access;
      await _remember(tokens: tokens, admin: false, userId: userId);
      _enterLive(
        snapshot: snapshot,
        admin: false,
        userId: userId,
        password: password,
      );
      return null;
    } on AdminApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Sign-in could not finish. Try again.';
    }
  }

  /// Opens a session saved on this device. A dead token is renewed once.
  Future<void> restore() async {
    final store = _sessions;
    if (store == null) {
      restoring = false;
      notifyListeners();
      return;
    }
    restoring = true;
    restoreError = null;
    notifyListeners();
    final saved = await store.read();
    if (saved == null) {
      restoring = false;
      sessionHeld = false;
      notifyListeners();
      return;
    }
    sessionHeld = true;
    final failure = await _resume(saved);
    restoring = false;
    if (failure == null) {
      restoreError = null;
    } else if (failure.unauthorized) {
      await store.clear();
      sessionHeld = false;
      restoreError = null;
    } else {
      restoreError = failure.message;
    }
    notifyListeners();
  }

  Future<AdminApiException?> _resume(StoredSession saved) async {
    try {
      var access = saved.access;
      var refresh = saved.refresh;
      try {
        await _api.assertAccess(access);
      } on AdminApiException catch (error) {
        if (error.status == 403) {
          // This account cannot open that probe. The feeds still decide.
        } else if (!error.unauthorized) {
          rethrow;
        } else {
          final renewed = await _api.refreshSession(refresh);
          access = renewed.access;
          refresh = renewed.refresh;
          final next = saved.copyWith(access: access, refresh: refresh);
          await _sessions?.save(next);
        }
      }
      _access = access;
      final snapshot = saved.admin
          ? await _api.loadAdmin(access: access, login: saved.login)
          : await _api.loadStaffFeeds(access: access, login: saved.login);
      _enterLive(
        snapshot: snapshot,
        admin: saved.admin,
        userId: saved.userId,
        password: '',
      );
      return null;
    } on AdminApiException catch (error) {
      return error;
    } catch (_) {
      return const AdminApiException('Could not reach eswariconnects.com.');
    }
  }

  Future<void> _remember({
    required AuthTokens tokens,
    required bool admin,
    required String userId,
  }) async {
    final store = _sessions;
    if (store == null) return;
    try {
      await store.save(
        StoredSession(
          access: tokens.access,
          refresh: tokens.refresh,
          admin: admin,
          userId: userId,
          login: tokens.login,
        ),
      );
      sessionHeld = false;
      restoreError = null;
    } catch (_) {
      // The account is already signed in. Storage can fail on a hot restart
      // before the secure-storage plugin is in the running build.
    }
  }

  void _enterLive({
    required AdminSnapshot snapshot,
    required bool admin,
    required String userId,
    required String password,
  }) {
    if (admin) {
      adminSnapshot = snapshot;
      staffSnapshot = null;
    } else {
      staffSnapshot = snapshot;
      adminSnapshot = null;
    }
    isAdmin = admin;
    loggedIn = true;
    if (snapshot.firstName.isNotEmpty) firstName = snapshot.firstName;
    if (snapshot.lastName.isNotEmpty) lastName = snapshot.lastName;
    this.userId = userId;
    this.password = password;
    unreadNotifications = !admin && snapshot.unreadNotifications == 0
        ? snapshot.unreadAnnouncementCount
        : snapshot.unreadNotifications;
    section = AppSection.dashboard;
    adminDestinationId = AdminNav.home.id;
    staffDestinationId = 'my-work';
    openProjectId = null;
    notifyListeners();
  }

  void signOut() {
    loggedIn = false;
    isAdmin = false;
    _access = null;
    adminSnapshot = null;
    staffSnapshot = null;
    sessionHeld = false;
    restoreError = null;
    restoring = false;
    section = AppSection.dashboard;
    adminDestinationId = AdminNav.home.id;
    staffDestinationId = 'my-work';
    openProjectId = null;
    notifyListeners();
    final pending = _sessions?.clear();
    if (pending != null) {
      pending.then((_) {}, onError: (_) {});
    }
  }

  void go(AppSection next) {
    section = next;
    openProjectId = null;
    if (isAdmin) {
      adminDestinationId = AdminNav.idForSection(next) ?? adminDestinationId;
    }
    notifyListeners();
  }

  void openAdmin(String id) {
    final destination = AdminNav.find(id);
    adminDestinationId = destination.id;
    if (!isAdmin) staffDestinationId = destination.id;
    final next = destination.section;
    if (next != null) section = next;
    openProjectId = null;
    notifyListeners();
  }

  void openStaff(String id) {
    staffDestinationId = id;
    if (id == 'my-work') {
      section = AppSection.dashboard;
    } else {
      final destination = AdminNav.find(id);
      if (destination.id == id) {
        adminDestinationId = id;
        final next = destination.section;
        if (next != null) section = next;
      }
    }
    openProjectId = null;
    notifyListeners();
  }

  void showProject(String? id) {
    openProjectId = id;
    notifyListeners();
  }

  void setDarkMode(bool enabled) {
    themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setCompactView(bool enabled) {
    compactView = enabled;
    notifyListeners();
  }

  void setAutoRefresh(int seconds) {
    autoRefreshSeconds = seconds;
    notifyListeners();
  }

  void setNotifications(bool enabled) {
    notificationsEnabled = enabled;
    notifyListeners();
  }

  void updateProfile({required String first, required String last}) {
    firstName = first.trim();
    lastName = last.trim();
    notifyListeners();
  }

  void changePassword(String next) {
    password = next;
    notifyListeners();
  }

  void dismissBanner() {
    bannerVisible = false;
    notifyListeners();
  }

  void markNotificationsRead() {
    if (unreadNotifications == 0) return;
    unreadNotifications = 0;
    notifyListeners();
  }

  void addLeave(LeaveRequest request) {
    leaves.insert(0, request);
    notifyListeners();
  }

  void addCall(CallRecord call) {
    calls.insert(0, call);
    totalCalls += 1;
    switch (call.status) {
      case 'Answered':
        answeredCalls += 1;
      case 'Pending':
        pendingCalls += 1;
      default:
        missedCalls += 1;
    }
    notifyListeners();
  }

  void addLead(Lead lead) {
    leads.insert(0, lead);
    notifyListeners();
  }

  void addProject(Project project) {
    projects.insert(0, project);
    notifyListeners();
  }

  void addTask(TaskItem task) {
    tasks.insert(0, task);
    notifyListeners();
  }

  void updateTask(TaskItem task) {
    final index = tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    tasks[index] = task;
    notifyListeners();
  }

  void deleteTask(String id) {
    tasks.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<List<CapitalCall>> capitalCallBook({
    void Function(List<CapitalCall> loaded, int total)? onPage,
  }) {
    return _authed(
      (access) => _api.capitalCallBook(access: access, onPage: onPage),
    );
  }

  Future<List<GroupCall>> groupCallBook({
    void Function(List<GroupCall> loaded, int total)? onPage,
  }) {
    return _authed(
      (access) => _api.groupCallBook(access: access, onPage: onPage),
    );
  }

  Future<GroupConversion> groupConversion({
    required DateTime from,
    required DateTime to,
  }) {
    return _authed(
      (access) => _api.groupConversion(access: access, from: from, to: to),
    );
  }

  Future<UnifiedAnalytics> unifiedAnalytics(String period) {
    return _authed(
      (access) => _api.unifiedAnalytics(access: access, period: period),
    );
  }

  Future<List<InsightSchedule>> insightSchedules() {
    return _authed((access) => _api.insightSchedules(access: access));
  }

  Future<AppBranding> appBranding() {
    return _authed((access) => _api.appBranding(access: access));
  }

  Future<AseCallPage> aseCalls(AseCallQuery query) {
    return _authed((access) => _api.aseCalls(access: access, query: query));
  }

  Future<int> aseFollowUpCount(DateTime? day) {
    return _authed((access) => _api.aseFollowUpCount(access: access, day: day));
  }

  Future<int> aseAnsweredCount(AseCallQuery query) {
    return _authed(
      (access) => _api.aseCallCount(
        access: access,
        query: query.copyWith(status: 'answered', page: 1),
      ),
    );
  }

  Future<AseLeadPage> aseLeads(AseLeadQuery query) {
    return _authed((access) => _api.aseLeads(access: access, query: query));
  }

  Future<AseLeadCounts> aseLeadCounts(AseLeadQuery query) {
    return _authed(
      (access) => _api.aseLeadCounts(access: access, query: query),
    );
  }

  Future<List<AseActivity>> aseActivity() {
    return _authed((access) => _api.activityLogs(access: access));
  }

  Future<List<AseActivity>> groupActivity() {
    return _authed((access) => _api.activityLogs(access: access, companyId: 1));
  }

  Future<List<AseActivity>> capitalActivity() {
    return _authed((access) => _api.activityLogs(access: access, companyId: 3));
  }

  Future<int> aseReportLeads({int? personId, DateTime? from, DateTime? to}) {
    return _authed(
      (access) => _api.aseReportTotal(
        access: access,
        path: '/ase-leads/',
        personKey: 'created_by',
        personId: personId,
        from: from,
        to: to,
      ),
    );
  }

  Future<int> aseReportCustomers({
    int? personId,
    DateTime? from,
    DateTime? to,
  }) {
    return _authed(
      (access) => _api.aseReportTotal(
        access: access,
        path: '/ase/customers/',
        personKey: 'assigned_to',
        personId: personId,
        from: from,
        to: to,
      ),
    );
  }

  Future<List<AseLeadCreator>> aseLeadCreators() {
    return _authed((access) => _api.aseLeadCreators(access: access));
  }

  Future<List<AseNote>> aseLeadNotes(int id) {
    return _authed((access) => _api.aseLeadNotes(access: access, id: id));
  }

  Future<AseCallDetail> aseCallDetail(int id) {
    return _authed((access) => _api.aseCallDetail(access: access, id: id));
  }

  /// Reloads the admin console after a write. Returns an error message, or null.
  Future<List<CapitalBankRate>> capitalBankRates({String? loanType}) {
    return _authed(
      (access) => _api.capitalBankRates(access: access, loanType: loanType),
    );
  }

  Future<String?> writeAdmin({
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {
    final token = _access;
    if (token == null || token.isEmpty) {
      return 'Sign in again before saving.';
    }
    try {
      await _api.send(access: token, method: method, path: path, body: body);
    } on AdminApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'The change could not be saved.';
    }
    return await _reloadAfterWrite(token) ? null : savedNeedsRefreshMessage;
  }

  /// Sends a bulk import, then reloads like [writeAdmin].
  /// [bytes] uploads the original file; otherwise [body] is posted as JSON.
  Future<ImportOutcome> importAdmin({
    required String path,
    Map<String, dynamic>? body,
    List<int>? bytes,
    String filename = '',
    String field = 'file',
    Map<String, String> fields = const {},
  }) async {
    final token = _access;
    if (token == null || token.isEmpty) {
      return const ImportOutcome(error: 'Sign in again before importing.');
    }
    final ImportResult result;
    try {
      final reply = bytes != null
          ? await _api.importFile(
              access: token,
              path: path,
              field: field,
              bytes: bytes,
              filename: filename,
              fields: fields,
            )
          : await _api.importRows(access: token, path: path, body: body ?? const {});
      result = ImportResult.fromResponse(reply);
    } on AdminApiException catch (error) {
      return ImportOutcome(error: error.message);
    } catch (_) {
      return const ImportOutcome(error: 'The import could not be sent.');
    }
    final refreshed = await _reloadAfterWrite(token);
    return ImportOutcome(result: result, refreshed: refreshed);
  }

  /// Creates each row with its own POST to [path], a few at a time.
  /// [lines] are the sheet row numbers used in error lines.
  Future<ImportOutcome> importEachRow({
    required String path,
    required List<Map<String, dynamic>> rows,
    required List<int> lines,
  }) async {
    final token = _access;
    if (token == null || token.isEmpty) {
      return const ImportOutcome(error: 'Sign in again before importing.');
    }
    var imported = 0;
    final errors = <String>[];
    for (var start = 0; start < rows.length; start += _importBatch) {
      final failures = await Future.wait([
        for (final row in rows.skip(start).take(_importBatch)) _createRow(token, path, row),
      ]);
      for (var index = 0; index < failures.length; index++) {
        final failure = failures[index];
        if (failure == null) {
          imported++;
        } else {
          errors.add('Row ${lines[start + index]}: $failure');
        }
      }
    }
    final result = ImportResult(imported: imported, errors: errors);
    if (imported == 0) return ImportOutcome(result: result);
    return ImportOutcome(result: result, refreshed: await _reloadAfterWrite(token));
  }

  Future<String?> _createRow(String token, String path, Map<String, dynamic> body) async {
    try {
      await _api.send(access: token, method: 'POST', path: path, body: body);
      return null;
    } on AdminApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'The row could not be saved.';
    }
  }

  /// Sets `lead_id` on task rows whose `lead_phone` matches an Eswari Group lead.
  /// Returns the rows and a note for each row left without a lead.
  Future<(List<Map<String, dynamic>>, List<String>)> linkGroupLeads(
    List<Map<String, dynamic>> rows,
    List<int> lines,
  ) async {
    final token = _access;
    final phones = {
      for (final row in rows)
        if (row['lead_id'] == null && row['lead_phone'] != null) '${row['lead_phone']}',
    }.toList();
    final ids = <String, int?>{};
    if (token != null && token.isNotEmpty) {
      for (var start = 0; start < phones.length; start += _importBatch) {
        final batch = phones.skip(start).take(_importBatch).toList();
        final found = await Future.wait([
          for (final phone in batch) _groupLeadId(token, phone),
        ]);
        for (var index = 0; index < batch.length; index++) {
          ids[batch[index]] = found[index];
        }
      }
    }
    final linked = <Map<String, dynamic>>[];
    final notes = <String>[];
    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final phone = row['lead_phone'];
      final id = phone == null ? null : ids['$phone'];
      if (row['lead_id'] == null && id == null) {
        notes.add('Row ${lines[index]}: no Eswari Group lead has phone $phone, so this task has no lead.');
      }
      linked.add(id == null ? row : {...row, 'lead_id': id});
    }
    return (linked, notes);
  }

  Future<int?> _groupLeadId(String token, String phone) async {
    try {
      return await _api.groupLeadIdForPhone(access: token, phone: phone);
    } catch (_) {
      return null;
    }
  }

  static const _importBatch = 5;

  Future<bool> _reloadAfterWrite(String token) async {
    final current = adminSnapshot;
    final staff = staffSnapshot;
    try {
      if (current != null) {
        adminSnapshot = await _api.loadAdmin(
          access: token,
          login: {
            'user': {
              'id': current.accountUserId,
              'first_name': current.firstName,
              'last_name': current.lastName,
              'email': current.email,
              'phone': current.phone,
              'role': current.accountRole,
            },
            'company': {'name': current.companyName},
          },
        );
        notifyListeners();
      } else if (staff != null) {
        staffSnapshot = await _api.loadStaffFeeds(
          access: token,
          login: {
            'user': {
              'id': staff.accountUserId,
              'first_name': staff.firstName,
              'last_name': staff.lastName,
              'email': staff.email,
              'phone': staff.phone,
              'role': staff.accountRole,
            },
            'company': {'name': staff.companyName},
          },
        );
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Uploads a project image and returns the link the website stores.
  Future<String> uploadProjectImage({
    required String path,
    required List<int> bytes,
    required String filename,
  }) {
    if (_access == null || _access!.isEmpty) {
      throw const AdminApiException('Sign in again before saving.');
    }
    return _authed(
      (access) => _api.uploadImage(
        access: access,
        path: path,
        bytes: bytes,
        filename: filename,
      ),
    );
  }

  Future<T> _authed<T>(Future<T> Function(String access) run) async {
    final token = _access;
    if (token == null || token.isEmpty) {
      throw const AdminApiException('Sign in to load calls.');
    }
    try {
      return await run(token);
    } on AdminApiException catch (error) {
      if (!error.unauthorized) rethrow;
      final saved = await _sessions?.read();
      if (saved == null) rethrow;
      final renewed = await _api.refreshSession(saved.refresh);
      _access = renewed.access;
      await _sessions?.save(
        saved.copyWith(access: renewed.access, refresh: renewed.refresh),
      );
      return run(renewed.access);
    }
  }

  String nextId(String prefix) {
    _sequence += 1;
    return '$prefix-$_sequence';
  }
}

class AppScope extends InheritedNotifier<AppModel> {
  const AppScope({super.key, required AppModel model, required super.child})
    : super(notifier: model);

  static AppModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found above this widget.');
    return scope!.notifier!;
  }
}
