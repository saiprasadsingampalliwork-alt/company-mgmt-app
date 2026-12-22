import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/admin_snapshot.dart';

class AdminApiException implements Exception {
  const AdminApiException(this.message, {this.status});

  final String message;
  final int? status;

  bool get unauthorized => status == 401;

  @override
  String toString() => message;
}

/// A sentence safe to show on screen. Other exceptions keep [fallback].
String shownError(Object error, String fallback) {
  if (error is AdminApiException && error.message.trim().isNotEmpty) {
    return error.message.trim();
  }
  return fallback;
}

class AuthTokens {
  const AuthTokens({
    required this.access,
    required this.refresh,
    required this.login,
  });

  final String access;
  final String refresh;
  final Map<String, dynamic> login;

  AuthTokens copyWith({String? access, String? refresh}) {
    return AuthTokens(
      access: access ?? this.access,
      refresh: refresh ?? this.refresh,
      login: login,
    );
  }
}

/// Reads the admin console from https://eswariconnects.com.
class AdminApi {
  AdminApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _root = 'https://eswariconnects.com/api';

  Future<AuthTokens> openSession({
    required String email,
    required String password,
  }) async {
    final decoded = await _post(
      '/auth/login/',
      {'email': email, 'password': password},
      signIn: true,
    );
    return _tokens(decoded);
  }

  Future<AuthTokens> refreshSession(String refresh) async {
    final decoded = await _post('/auth/token/refresh/', {'refresh': refresh});
    final access = decoded['access'];
    if (access is! String || access.isEmpty) {
      throw const AdminApiException(
        'The session could not be renewed.',
        status: 401,
      );
    }
    final next = decoded['refresh'];
    return AuthTokens(
      access: access,
      refresh: next is String && next.isNotEmpty ? next : refresh,
      login: const {},
    );
  }

  /// Confirms the access token still works. A 401 means it should be renewed.
  Future<void> assertAccess(String access) async {
    await _get('/announcements/', _bearer(access));
  }

  Future<AdminSnapshot> load({
    required String email,
    required String password,
  }) async {
    final session = await openSession(email: email, password: password);
    return loadAdmin(access: session.access, login: session.login);
  }

  Future<AdminSnapshot> loadAdmin({
    required String access,
    required Map<String, dynamic> login,
  }) async {
    final headers = _bearer(access);
    const paths = <String, String>{
      'companies': '/auth/companies/',
      'users': '/auth/users/?page=1&page_size=200',
      'pending': '/auth/users/pending/',
      'announcements': '/announcements/',
      'leaves': '/leaves/?page=1&page_size=200',
      'birthdays': '/birthdays/?page=1&page_size=200',
      'birthdaysToday': '/birthdays/today_birthdays/',
      'birthdaysUpcoming': '/birthdays/upcoming_birthdays/',
      'holidays': '/holidays/?page=1&page_size=200',
      'notifications': '/notifications/',
      'groupCalls': '/customers/?page=1&page_size=50&company=1',
      'aseCalls': '/ase/customers/?page=1&page_size=50&company=2',
      'aseStats': '/ase/customers/stats/?company=2',
      'aseOverdue':
          '/ase/customers/overdue_follow_ups/?count_only=true&company=2',
      'aseFollowUps': '/ase/customers/follow_ups/',
      'aseTeam': '/ase/customers/team_performance/?company=2',
      'aseTasks': '/ase-leads/tasks/my-tasks/?page=1&page_size=200',
      'activity':
          '/activity-logs/?page=1&page_size=200&company=2&ordering=-created_at',
      'groupActivity':
          '/activity-logs/?page=1&page_size=200&company=1&ordering=-created_at',
      'capitalActivity':
          '/activity-logs/?page=1&page_size=200&company=3&ordering=-created_at',
      'aseLeads': '/ase-leads/?page=1&page_size=50&company=2',
      'aseLeadStats': '/ase-leads/stats/?company=2',
      'groupLeads': '/leads/?page=1&page_size=200&company=1',
      'hotLeads': '/leads/?status=hot&page=1&page_size=1&company=1',
      'projects': '/projects/?page=1&page_size=200&company=1',
      'groupTasks': '/tasks/?page=1&page_size=10000&company=1',
      'capitalCalls': '/capital/customers/?page=1&page_size=100',
      'loans': '/capital/loans/?page=1&page_size=200',
      'services': '/capital/services/?page=1&page_size=200',
      'capitalTasks': '/capital/tasks/?page=1&page_size=200',
      'capitalLeads': '/capital/leads/?page=1&page_size=50',
    };
    final feeds = <String, dynamic>{};
    final warnings = <String>[];
    await Future.wait(
      paths.entries.map((entry) async {
        try {
          feeds[entry.key] = await _get(entry.value, headers);
        } catch (error) {
          warnings.add(entry.key);
        }
      }),
    );
    const fullLists = [
      'users',
      'announcements',
      'birthdays',
      'holidays',
      'leaves',
      'groupLeads',
      'groupTasks',
      'projects',
      'capitalTasks',
      'loans',
      'services',
      'aseTasks',
      'activity',
      'groupActivity',
      'capitalActivity',
    ];
    for (final key in fullLists) {
      final page = feeds[key];
      if (page is! Map || page['next'] is! String) continue;
      try {
        feeds[key] = await _followPages(page, headers, maxPages: 20);
      } catch (_) {
        warnings.add(key);
      }
    }
    return AdminSnapshot.parse(login: login, feeds: feeds, warnings: warnings);
  }

  /// Reads the feeds an employee account is allowed to open. GET only.
  Future<AdminSnapshot> loadStaff({
    required String userId,
    required String password,
  }) async {
    final session = await openSession(email: userId, password: password);
    return loadStaffFeeds(access: session.access, login: session.login);
  }

  Future<AdminSnapshot> loadStaffFeeds({
    required String access,
    required Map<String, dynamic> login,
  }) async {
    final headers = _bearer(access);
    final user = login['user'];
    final company = login['company'];
    final companyId = company is Map
        ? company['id']
        : user is Map
        ? user['company']
        : null;
    final code = company is Map ? '${company['code']}' : '';
    final name = company is Map ? '${company['name']}' : '';
    final role = user is Map ? '${user['role']}'.toLowerCase() : '';
    final id = companyId is int ? companyId : int.tryParse('$companyId');
    final paths = <String, String>{
      'announcements': '/announcements/',
      'unreadAnnouncements': '/announcements/unread/',
      'leaves': '/leaves/?page=1&page_size=200',
      'birthdaysToday': '/birthdays/today_birthdays/',
      'birthdaysUpcoming': '/birthdays/upcoming_birthdays/',
      'notifications': '/notifications/',
      'holidays': '/holidays/?page=1&page_size=200',
    };
    if (role == 'manager') {
      paths['users'] = '/auth/users/?page=1&page_size=200';
    }
    switch (_staffCompany(code: code, name: name, id: id)) {
      case 'ase':
        paths.addAll({
          'aseCalls': '/ase/customers/?page=1&page_size=50&company=2',
          'aseStats': '/ase/customers/stats/?company=2',
          'aseOverdue':
              '/ase/customers/overdue_follow_ups/?count_only=true&company=2',
          'aseLeads': '/ase-leads/?page=1&page_size=50&company=2',
          'aseLeadStats': '/ase-leads/stats/?company=2',
          'aseTasks': '/ase-leads/tasks/my-tasks/?page=1&page_size=200',
          'activity': '/activity-logs/?page=1&page_size=200&company=2&ordering=-created_at',
        });
      case 'capital':
        paths.addAll({
          'capitalCalls': '/capital/customers/?page=1&page_size=100',
          'loans': '/capital/loans/?page=1&page_size=200',
          'services': '/capital/services/?page=1&page_size=200',
          'capitalTasks': '/capital/tasks/?page=1&page_size=200',
          'capitalActivity': '/activity-logs/?page=1&page_size=200&company=3&ordering=-created_at',
        });
      case 'group':
        paths.addAll({
          'groupCalls': '/customers/?page=1&page_size=50&company=1',
          'groupLeads': '/leads/?page=1&page_size=200&company=1',
          'hotLeads': '/leads/?status=hot&page=1&page_size=1&company=1',
          'groupTasks': '/tasks/?page=1&page_size=10000&company=1',
          'projects': '/projects/?page=1&page_size=200&company=1',
          'groupActivity': '/activity-logs/?page=1&page_size=200&company=1&ordering=-created_at',
        });
    }
    final feeds = <String, dynamic>{};
    final warnings = <String>[];
    await Future.wait(
      paths.entries.map((entry) async {
        try {
          feeds[entry.key] = await _get(entry.value, headers);
        } catch (_) {
          warnings.add(entry.key);
        }
      }),
    );
    const fullLists = [
      'users',
      'leaves',
      'notifications',
      'groupLeads',
      'groupTasks',
      'projects',
      'aseTasks',
      'activity',
      'groupActivity',
      'capitalActivity',
      'capitalTasks',
      'loans',
      'services',
    ];
    for (final key in fullLists) {
      final page = feeds[key];
      if (page is! Map || page['next'] is! String) continue;
      try {
        feeds[key] = await _followPages(page, headers, maxPages: 20);
      } catch (_) {
        warnings.add(key);
      }
    }
    return AdminSnapshot.parse(login: login, feeds: feeds, warnings: warnings);
  }

  AuthTokens _tokens(Map<String, dynamic> decoded) {
    final access = decoded['access'];
    final refresh = decoded['refresh'];
    if (access is! String ||
        access.isEmpty ||
        refresh is! String ||
        refresh.isEmpty) {
      throw const AdminApiException('Sign-in did not return a session.');
    }
    return AuthTokens(
      access: access,
      refresh: refresh,
      login: {
        'user': decoded['user'],
        'company': decoded['company'],
        'companies': decoded['companies'],
      },
    );
  }

  Map<String, String> _bearer(String access) => {
    'Authorization': 'Bearer $access',
    'Accept': 'application/json',
  };

  Future<Map<String, dynamic>> _followPages(
    Map<dynamic, dynamic> first,
    Map<String, String> headers, {
    int maxPages = 4,
  }) async {
    final results = <dynamic>[...(first['results'] as List? ?? const [])];
    var next = first['next'];
    var guard = 0;
    while (next is String && next.isNotEmpty && guard < maxPages) {
      guard += 1;
      final uri = _apiUri(next);
      final response = await _send(() => _client.get(uri, headers: headers));
      final decoded = _decode(response);
      if (response.statusCode >= 400 ||
          decoded is! Map ||
          decoded['results'] is! List) {
        break;
      }
      results.addAll(decoded['results'] as List);
      next = decoded['next'];
    }
    return {...Map<String, dynamic>.from(first), 'results': results};
  }

  /// POST, PUT, PATCH, or DELETE for an admin write. An empty success body is fine.
  Future<void> send({
    required String access,
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {
    final headers = {..._bearer(access)};
    final encoded = body == null ? null : jsonEncode(body);
    if (encoded != null) headers['Content-Type'] = 'application/json';
    final uri = Uri.parse('$_root$path');
    final response = await _send(() {
      switch (method) {
        case 'POST':
          return _client.post(uri, headers: headers, body: encoded);
        case 'PUT':
          return _client.put(uri, headers: headers, body: encoded);
        case 'PATCH':
          return _client.patch(uri, headers: headers, body: encoded);
        case 'DELETE':
          return _client.delete(uri, headers: headers);
        default:
          throw AdminApiException('Cannot send $method.');
      }
    });
    final decoded = _decode(response);
    if (response.statusCode >= 400) {
      throw AdminApiException(
        _errorMessage(decoded, response.statusCode, write: true),
        status: response.statusCode,
      );
    }
  }

  /// Posts one image the same way the website does. The field name is `image`.
  Future<String> uploadImage({
    required String access,
    required String path,
    required List<int> bytes,
    required String filename,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_root$path'));
    request.headers.addAll(_bearer(access));
    request.headers['Accept'] = 'application/json';
    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: filename,
        contentType: _imageType(filename),
      ),
    );
    http.StreamedResponse streamed;
    try {
      streamed = await request.send().timeout(const Duration(seconds: 30));
    } catch (error) {
      developer.log('Upload failed: $error', name: 'connects');
      throw const AdminApiException(
        'Could not reach eswariconnects.com. Check the connection and try again.',
      );
    }
    final response = await http.Response.fromStream(streamed);
    final decoded = _decode(response);
    if (response.statusCode >= 400) {
      throw AdminApiException(
        _errorMessage(decoded, response.statusCode, write: true),
        status: response.statusCode,
      );
    }
    final url = _uploadedUrl(decoded);
    if (url == null) {
      throw const AdminApiException('The upload did not return an image link.');
    }
    return _absoluteMedia(url);
  }

  /// Uploads a spreadsheet as `multipart/form-data` and returns the decoded reply.
  Future<dynamic> importFile({
    required String access,
    required String path,
    required String field,
    required List<int> bytes,
    required String filename,
    Map<String, String> fields = const {},
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_root$path'));
    request.headers.addAll(_bearer(access));
    request.fields.addAll(fields);
    request.files.add(
      http.MultipartFile.fromBytes(
        field,
        bytes,
        filename: filename,
        contentType: _sheetType(filename),
      ),
    );
    http.StreamedResponse streamed;
    try {
      streamed = await _client.send(request).timeout(_importTimeout);
    } catch (error) {
      developer.log('Import upload failed: $error', name: 'connects');
      throw const AdminApiException(
        'Could not reach eswariconnects.com. Check the connection and try again.',
      );
    }
    return _importReply(await http.Response.fromStream(streamed));
  }

  /// Posts rows read in the app as one JSON body and returns the decoded reply.
  Future<dynamic> importRows({
    required String access,
    required String path,
    required Map<String, dynamic> body,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_root$path'),
            headers: {..._bearer(access), 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_importTimeout);
    } catch (error) {
      developer.log('Import failed: $error', name: 'connects');
      throw const AdminApiException(
        'Could not reach eswariconnects.com. Check the connection and try again.',
      );
    }
    return _importReply(response);
  }

  /// Id of the Eswari Group lead whose phone ends in the same ten digits, or null.
  Future<int?> groupLeadIdForPhone({
    required String access,
    required String phone,
  }) async {
    final wanted = _lastTenDigits(phone);
    if (wanted.length < 10) return null;
    final decoded = await _get(
      Uri(path: '/leads/', queryParameters: {'company': '1', 'search': wanted}).toString(),
      _bearer(access),
    );
    for (final item in _resultList(decoded)) {
      final id = item['id'];
      if (id is int && _lastTenDigits('${item['phone'] ?? ''}') == wanted) return id;
    }
    return null;
  }

  static String _lastTenDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  static const _importTimeout = Duration(seconds: 120);

  dynamic _importReply(http.Response response) {
    final decoded = _decode(response);
    if (response.statusCode >= 400) {
      throw AdminApiException(
        _errorMessage(decoded, response.statusCode, write: true),
        status: response.statusCode,
      );
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> body, {
    bool signIn = false,
  }) async {
    final response = await _send(
      () => _client.post(
        Uri.parse('$_root$path'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ),
    );
    final decoded = _decode(response);
    if (response.statusCode >= 400) {
      throw AdminApiException(
        _errorMessage(decoded, response.statusCode, signIn: signIn),
        status: response.statusCode,
      );
    }
    if (decoded is! Map) {
      throw const AdminApiException('Unexpected sign-in response.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<AseCallPage> aseCalls({
    required String access,
    required AseCallQuery query,
    int pageSize = 50,
  }) async {
    final decoded = await _get(
      _aseCallPath(query, pageSize: pageSize),
      _bearer(access),
    );
    final rows = decoded is Map ? decoded['results'] : decoded;
    final calls = <AseCall>[
      for (final item in rows is List ? rows : const [])
        if (item is Map) AseCall.fromJson(Map<String, dynamic>.from(item)),
    ];
    final total = decoded is Map && decoded['count'] is num
        ? (decoded['count'] as num).toInt()
        : calls.length;
    return AseCallPage(calls: calls, total: total);
  }

  /// The whole Eswari Group call book. The website filters this list itself.
  ///
  /// Pages are 100 rows, the size the website asks for. [onPage] receives the
  /// Eswari Group rows loaded so far, and the group total, before the last page.
  Future<List<GroupCall>> groupCallBook({
    required String access,
    void Function(List<GroupCall> loaded, int total)? onPage,
  }) async {
    final headers = _bearer(access);
    final first = await _get(
      '/customers/?page=1&page_size=100&company=1',
      headers,
    );
    final loaded = <GroupCall>[];
    var skipped = 0;
    void addPage(dynamic page) {
      for (final item in _resultList(page)) {
        if (!GroupCall.inEswariGroup(item)) {
          skipped += 1;
          continue;
        }
        loaded.add(GroupCall.fromJson(item));
      }
    }

    addPage(first);
    final serverCount = first is Map && first['count'] is num
        ? (first['count'] as num).toInt()
        : null;
    void publish() {
      final total = skipped == 0
          ? (serverCount ?? loaded.length)
          : loaded.length;
      onPage?.call(List<GroupCall>.from(loaded), total);
    }

    publish();
    var next = first is Map ? first['next'] : null;
    var guard = 0;
    while (next is String && next.isNotEmpty && guard < 50) {
      guard += 1;
      final uri = _apiUri(next);
      final response = await _send(() => _client.get(uri, headers: headers));
      final decoded = _decode(response);
      if (response.statusCode >= 400 ||
          decoded is! Map ||
          decoded['results'] is! List) {
        break;
      }
      addPage(decoded);
      publish();
      next = decoded['next'];
    }
    return loaded;
  }

  /// The Eswari Capital call book. The website asks for 100 rows a page.
  Future<List<CapitalCall>> capitalCallBook({
    required String access,
    void Function(List<CapitalCall> loaded, int total)? onPage,
  }) async {
    final headers = _bearer(access);
    final first = await _get(
      '/capital/customers/?page=1&page_size=100',
      headers,
    );
    final loaded = <CapitalCall>[];
    void addPage(dynamic page) {
      for (final item in _resultList(page)) {
        loaded.add(CapitalCall.fromJson(item));
      }
    }

    addPage(first);
    final serverCount = first is Map && first['count'] is num
        ? (first['count'] as num).toInt()
        : loaded.length;
    onPage?.call(List<CapitalCall>.from(loaded), serverCount);
    var next = first is Map ? first['next'] : null;
    var guard = 0;
    while (next is String && next.isNotEmpty && guard < 50) {
      guard += 1;
      final uri = _apiUri(next);
      final response = await _send(() => _client.get(uri, headers: headers));
      final decoded = _decode(response);
      if (response.statusCode >= 400 ||
          decoded is! Map ||
          decoded['results'] is! List) {
        break;
      }
      addPage(decoded);
      onPage?.call(List<CapitalCall>.from(loaded), serverCount);
      next = decoded['next'];
    }
    return loaded;
  }

  /// Eswari Group customer-to-lead conversion for [from] through [to].
  ///
  /// The rate uses the selected dates. The trend asks for that many days,
  /// which is what the website sends. Top converters are not date-filtered.
  Future<GroupConversion> groupConversion({
    required String access,
    required DateTime from,
    required DateTime to,
  }) async {
    final headers = _bearer(access);
    final start = _isoDay(from);
    final end = _isoDay(to);
    final span = DateTime(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime(from.year, from.month, from.day)).inDays;
    final days = span < 1 ? 1 : span;
    Future<dynamic> read(String path) async {
      try {
        return await _get(path, headers);
      } catch (_) {
        return null;
      }
    }

    final results = await Future.wait([
      read(
        '/customers/analytics/conversion-rate/?start_date=$start&end_date=$end&company=1',
      ),
      read('/customers/analytics/conversion-by-user/?company=1'),
      read('/customers/analytics/conversion-trend/?days=$days&company=1'),
    ]);
    if (results.every((item) => item == null)) {
      throw const AdminApiException('Could not load conversion analytics.');
    }
    return GroupConversion.fromJson(
      rate: results[0],
      users: results[1],
      trend: results[2],
    );
  }

  /// Cross-company insights for [period]. Each feed can fail on its own.
  /// Throws only when none of them return.
  ///
  /// Funnel and scorecards pass `company=all` and `role=all`. Overview,
  /// the trend, and report schedules do not take a company.
  Future<UnifiedAnalytics> unifiedAnalytics({
    required String access,
    required String period,
  }) async {
    final headers = _bearer(access);
    final grain = UnifiedAnalytics.granularity(period);
    Future<dynamic> read(String path) async {
      try {
        return await _get(path, headers);
      } catch (_) {
        return null;
      }
    }

    final results = await Future.wait([
      read('/insights/overview/?period=$period'),
      read('/insights/funnel/?period=$period&company=all'),
      read('/insights/scorecards/?period=$period&company=all&role=all'),
      read('/insights/revenue-trend/?period=$period&granularity=$grain'),
    ]);
    if (results.every((item) => item == null)) {
      throw const AdminApiException('Could not load unified analytics.');
    }
    return UnifiedAnalytics.fromParts(
      overview: results[0],
      funnel: results[1],
      scorecards: results[2],
      trend: results[3],
    );
  }

  Future<AppBranding> appBranding({required String access}) async {
    final decoded = await _get('/app-settings/', _bearer(access));
    if (decoded is! Map) {
      throw const AdminApiException('Could not load branding.');
    }
    return AppBranding.fromJson(decoded);
  }

  Future<List<InsightSchedule>> insightSchedules({
    required String access,
  }) async {
    final decoded = await _get('/insights/report-schedules/', _bearer(access));
    return InsightSchedule.listFrom(decoded);
  }

  Future<int> aseFollowUpCount({required String access, DateTime? day}) async {
    final path = day == null
        ? '/ase/customers/follow_ups/'
        : Uri(
            path: '/ase/customers/follow_ups/',
            queryParameters: {'date': _isoDay(day)},
          ).toString();
    final decoded = await _get(path, _bearer(access));
    if (decoded is Map && decoded['count'] is num) {
      return (decoded['count'] as num).toInt();
    }
    return _resultList(decoded).length;
  }

  Future<int> aseCallCount({
    required String access,
    required AseCallQuery query,
  }) async {
    final page = await aseCalls(
      access: access,
      query: query.copyWith(page: 1),
      pageSize: 1,
    );
    return page.total;
  }

  Future<AseLeadPage> aseLeads({
    required String access,
    required AseLeadQuery query,
    int pageSize = 50,
  }) async {
    final decoded = await _get(
      _aseLeadPath(query, pageSize: pageSize),
      _bearer(access),
    );
    final rows = decoded is Map ? decoded['results'] : decoded;
    final leads = <AseLead>[
      for (final item in rows is List ? rows : const [])
        if (item is Map) AseLead.fromJson(Map<String, dynamic>.from(item)),
    ];
    final total = decoded is Map && decoded['count'] is num
        ? (decoded['count'] as num).toInt()
        : leads.length;
    return AseLeadPage(leads: leads, total: total);
  }

  Future<int> aseLeadCount({
    required String access,
    required AseLeadQuery query,
  }) async {
    final page = await aseLeads(
      access: access,
      query: query.copyWith(page: 1),
      pageSize: 1,
    );
    return page.total;
  }

  Future<AseLeadCounts> aseLeadCounts({
    required String access,
    required AseLeadQuery query,
  }) async {
    final base = query.copyWith(status: 'all', page: 1);
    Future<int> count(String status) {
      return aseLeadCount(
        access: access,
        query: base.copyWith(status: status),
      );
    }

    final counts = await Future.wait([
      count('new'),
      count('demo_done'),
      count('presentation'),
      count('quotation'),
    ]);
    return AseLeadCounts(
      fresh: counts[0],
      demos: counts[1],
      presentations: counts[2],
      quotations: counts[3],
    );
  }

  Future<List<AseActivity>> activityLogs({
    required String access,
    int companyId = 2,
  }) async {
    final headers = _bearer(access);
    final first = await _get(
      '/activity-logs/?page=1&page_size=200&company=$companyId&ordering=-created_at',
      headers,
    );
    final page = first is Map && first['next'] is String
        ? await _followPages(first, headers, maxPages: 10)
        : first;
    final rows = page is Map
        ? page['results']
        : page is List
        ? page
        : const [];
    return [
      for (final item in rows is List ? rows : const [])
        if (item is Map && _keepActivity(item, companyId))
          AseActivity.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<int> aseReportTotal({
    required String access,
    required String path,
    String? personKey,
    int? personId,
    DateTime? from,
    DateTime? to,
  }) async {
    final params = <String, String>{
      'page': '1',
      'page_size': '1',
      'company': '2',
    };
    if (personKey != null && personId != null) params[personKey] = '$personId';
    if (from != null) params['created_after'] = _isoDay(from);
    if (to != null) params['created_before'] = _isoDay(to);
    final decoded = await _get(
      Uri(path: path, queryParameters: params).toString(),
      _bearer(access),
    );
    if (decoded is Map && decoded['count'] is num) {
      return (decoded['count'] as num).toInt();
    }
    return 0;
  }

  Future<List<AseLeadCreator>> aseLeadCreators({required String access}) async {
    final decoded = await _get(
      '/ase-leads/creators/?company=2',
      _bearer(access),
    );
    return [
      for (final item in _resultList(decoded))
        if (item['id'] != null) AseLeadCreator.fromJson(item),
    ].where((creator) => creator.name.isNotEmpty).toList();
  }

  Future<List<AseNote>> aseLeadNotes({
    required String access,
    required int id,
  }) async {
    final decoded = await _get(
      '/ase-leads/$id/notes_history/',
      _bearer(access),
    );
    return [for (final item in _resultList(decoded)) AseNote.fromJson(item)]
        .where((note) => note.content.isNotEmpty)
        .toList();
  }

  String _aseLeadPath(AseLeadQuery query, {required int pageSize}) {
    final params = <String, String>{
      'page': '${query.page}',
      'page_size': '$pageSize',
      'company': '2',
    };
    final search = query.search.trim();
    if (search.isNotEmpty) params['search'] = search;
    if (query.status != 'all') params['status'] = query.status;
    if (query.priority != 'all') params['priority'] = query.priority;
    if (query.industry != 'all') params['industry'] = query.industry;
    if (query.createdBy != 'all') params['created_by'] = query.createdBy;
    if (query.from != null) params['date_from'] = _isoDay(query.from!);
    if (query.to != null) params['date_to'] = _isoDay(query.to!);
    return Uri(path: '/ase-leads/', queryParameters: params).toString();
  }

  Future<AseCallDetail> aseCallDetail({
    required String access,
    required int id,
  }) async {
    final headers = _bearer(access);
    final logsRaw = await _get('/ase/customers/$id/call_logs/', headers);
    final notesRaw = await _get('/ase/customers/$id/notes_history/', headers);
    return AseCallDetail(
      logs: [
        for (final item in _resultList(logsRaw)) AseCallLog.fromJson(item),
      ],
      notes: [for (final item in _resultList(notesRaw)) AseNote.fromJson(item)]
          .where((note) => note.content.isNotEmpty)
          .toList(),
    );
  }

  Future<dynamic> _get(String path, Map<String, String> headers) async {
    final response = await _send(
      () => _client.get(Uri.parse('$_root$path'), headers: headers),
    );
    final decoded = _decode(response);
    if (response.statusCode >= 400) {
      throw AdminApiException(
        _errorMessage(decoded, response.statusCode),
        status: response.statusCode,
      );
    }
    return decoded;
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(const Duration(seconds: 30));
    } on AdminApiException {
      rethrow;
    } catch (error) {
      developer.log('Request failed: $error', name: 'connects');
      throw const AdminApiException(
        'Could not reach eswariconnects.com. Check the connection and try again.',
      );
    }
  }

  dynamic _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return null;
    }
  }

  String _aseCallPath(AseCallQuery query, {required int pageSize}) {
    final params = <String, String>{
      'page': '${query.page}',
      'page_size': '$pageSize',
      'company': '2',
    };
    final search = query.search.trim();
    if (search.isNotEmpty) params['search'] = search;
    if (query.status != 'all') params['call_status'] = query.status;
    if (query.assignee == 'unassigned') {
      params['assigned_to'] = 'unassigned';
    } else if (query.assignee != 'all') {
      params['assigned_to'] = query.assignee;
    }
    if (query.conversion == 'converted') params['is_converted'] = 'true';
    if (query.conversion == 'not_converted') params['is_converted'] = 'false';
    if (query.overdue) params['overdue'] = 'true';
    if (query.from != null) params['date_from'] = _isoDay(query.from!);
    if (query.to != null) params['date_to'] = _isoDay(query.to!);
    if (query.followUp != null)
      params['scheduled_date'] = _isoDay(query.followUp!);
    if (query.onDate != null) params['date'] = _isoDay(query.onDate!);
    return Uri(path: '/ase/customers/', queryParameters: params).toString();
  }

  /// Follows a Django `next` link on the API host so a redirect cannot drop
  /// the bearer token.
  Future<List<CapitalBankRate>> capitalBankRates({
    required String access,
    String? loanType,
  }) async {
    final type = loanType == null || loanType.isEmpty
        ? ''
        : '&loan_type=$loanType';
    final headers = _bearer(access);
    final decoded = await _get(
      '/capital/bank-rates/?is_active=true&page_size=100$type',
      headers,
    );
    final page = decoded is Map
        ? await _followPages(decoded, headers)
        : decoded;
    return [
      for (final item in _resultList(page)) CapitalBankRate.fromJson(item),
    ];
  }

  Uri _apiUri(String next) {
    final parsed = next.startsWith('http')
        ? Uri.parse(next)
        : Uri.parse('$_root$next');
    var path = parsed.path;
    if (path.startsWith('/api/')) path = path.substring(4);
    return Uri.parse('$_root$path').replace(query: parsed.query);
  }

  String _isoDay(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  List<Map<String, dynamic>> _resultList(dynamic decoded) {
    final rows = decoded is Map ? decoded['results'] : decoded;
    if (rows is! List) return const [];
    return [
      for (final item in rows)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  bool _keepActivity(Map item, int companyId) {
    final row = Map<String, dynamic>.from(item);
    if (companyId == 1) return GroupCall.inEswariGroup(row);
    final raw = row['company'] ?? row['company_detail'];
    final int? id = switch (raw) {
      Map() =>
        raw['id'] is num
            ? (raw['id'] as num).toInt()
            : int.tryParse('${raw['id']}'),
      num() => raw.toInt(),
      _ => int.tryParse('$raw'),
    };
    return id == null || id == companyId;
  }

  String _errorMessage(
    dynamic body,
    int status, {
    bool signIn = false,
    bool write = false,
  }) {
    final readable = _readableError(body);
    if (readable != null) return readable;
    if (signIn && (status == 400 || status == 401)) {
      return 'That email or password was not accepted.';
    }
    if (status == 401) return 'Sign in again.';
    if (write && status == 400) return 'That change was not accepted.';
    return 'The server returned $status.';
  }
}

String? _readableError(dynamic body) {
  if (body is! Map) return null;
  final lines = <String>[];
  for (final key in const ['detail', 'message', 'error']) {
    final sentence = _errorSentence(body[key]);
    if (sentence != null) lines.add(sentence);
  }
  for (final entry in body.entries) {
    final key = '${entry.key}';
    if (key == 'detail' || key == 'message' || key == 'error') continue;
    final sentence = _errorSentence(entry.value);
    if (sentence == null) continue;
    if (key == 'non_field_errors') {
      lines.add(sentence);
    } else {
      lines.add('${_fieldLabel(key)}: $sentence');
    }
  }
  if (lines.isEmpty) return null;
  return lines.join('\n');
}

String? _errorSentence(dynamic value) {
  if (value is String) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
  if (value is List) {
    final parts = <String>[];
    for (final item in value) {
      final sentence = _errorSentence(item);
      if (sentence != null) parts.add(sentence);
    }
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }
  if (value is Map) {
    final parts = <String>[];
    for (final item in value.values) {
      final sentence = _errorSentence(item);
      if (sentence != null) parts.add(sentence);
    }
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }
  return null;
}

String _fieldLabel(String key) {
  final words = key.replaceAll('_', ' ').trim();
  if (words.isEmpty) return key;
  return '${words[0].toUpperCase()}${words.substring(1)}';
}

MediaType _imageType(String filename) {
  final ext = filename.split('.').last.toLowerCase();
  final subtype = switch (ext) {
    'png' => 'png',
    'gif' => 'gif',
    'webp' => 'webp',
    'bmp' => 'bmp',
    'heic' => 'heic',
    'heif' => 'heif',
    _ => 'jpeg',
  };
  return MediaType('image', subtype);
}

MediaType _sheetType(String filename) {
  if (filename.toLowerCase().endsWith('.csv')) return MediaType('text', 'csv');
  return MediaType(
    'application',
    'vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );
}

String? _uploadedUrl(dynamic body) {
  if (body is! Map) return null;
  for (final key in const [
    'url',
    'image',
    'cover_image',
    'coverImage',
    'blueprint_image',
    'blueprintImage',
  ]) {
    final value = body[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

String _absoluteMedia(String url) {
  var value = url.trim();
  if (value.startsWith('//')) value = 'https:$value';
  if (value.startsWith('http://')) {
    value = value.replaceFirst('http://', 'https://');
  }
  if (value.startsWith('/')) return 'https://eswariconnects.com$value';
  if (value.startsWith('https://')) return value;
  return 'https://eswariconnects.com/media/$value';
}

/// ASE is company 2, Eswari Group is company 1, Eswari Capital is company 3.
String _staffCompany({
  required String code,
  required String name,
  required int? id,
}) {
  final normalized = code.toUpperCase();
  if (normalized == 'ASE' || id == 2 || name == 'ASE Technologies') {
    return 'ase';
  }
  if (normalized == 'ESWARI_CAP' || id == 3 || name == 'Eswari Capital') {
    return 'capital';
  }
  return 'group';
}

class CapitalBankRate {
  const CapitalBankRate({
    required this.bank,
    required this.loanType,
    required this.loanLabel,
    required this.minRate,
    required this.maxRate,
    required this.feePercent,
    required this.minTenure,
    required this.maxTenure,
    required this.features,
  });

  final String bank;
  final String loanType;
  final String loanLabel;
  final double? minRate;
  final double? maxRate;
  final double? feePercent;
  final int? minTenure;
  final int? maxTenure;
  final String features;

  factory CapitalBankRate.fromJson(Map<String, dynamic> item) {
    final type = _bankText(item['loan_type']);
    final label = _bankText(item['loan_type_display']);
    return CapitalBankRate(
      bank: _bankText(item['bank_name']),
      loanType: type,
      loanLabel: label.isEmpty ? _bankLabel(type) : label,
      minRate: _bankDouble(item['min_interest_rate']),
      maxRate: _bankDouble(item['max_interest_rate']),
      feePercent: _bankDouble(item['processing_fee_percent']),
      minTenure: _bankInt(item['min_tenure_months']),
      maxTenure: _bankInt(item['max_tenure_months']),
      features: _bankText(item['features']),
    );
  }
}

String _bankText(dynamic raw) => raw == null ? '' : '$raw'.trim();

double? _bankDouble(dynamic raw) {
  if (raw is num) return raw.toDouble();
  return double.tryParse(_bankText(raw));
}

int? _bankInt(dynamic raw) {
  if (raw is num) return raw.toInt();
  return int.tryParse(_bankText(raw).split('.').first);
}

String _bankLabel(String type) => switch (type) {
  'personal' => 'Personal Loan',
  'business' => 'Business Loan',
  'home' => 'Home Loan',
  'vehicle' => 'Vehicle Loan',
  'education' => 'Education Loan',
  'gold' => 'Gold Loan',
  'mortgage' => 'Mortgage Loan',
  _ => type,
};
