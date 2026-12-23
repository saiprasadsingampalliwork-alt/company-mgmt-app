import 'dart:math' as math;
import 'dart:ui';

import '../utils/format.dart';

/// One row the admin lists can render without knowing the source endpoint.
class AdminCard {
  const AdminCard({
    required this.title,
    this.id,
    this.subtitle = '',
    this.detail = '',
    this.status = '',
    this.imageUrl,
    this.companyId,
    this.at,
    this.phone = '',
    this.email = '',
    this.author = '',
    this.active = true,
    this.createdAt,
    this.expiresAt,
    this.companies = const [],
    this.companyIds = const [],
    this.roles = const [],
    this.documentName = '',
  });

  final String title;
  final int? id;
  final String subtitle;
  final String detail;
  final String status;
  final String? imageUrl;
  final int? companyId;
  final DateTime? at;
  final String phone;
  final String email;
  final String author;
  final bool active;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final List<String> companies;
  final List<int> companyIds;
  final List<String> roles;
  final String documentName;

  String get searchText =>
      '$title $subtitle $detail $status $phone $email $author'.toLowerCase();
}

class AdminPerson {
  const AdminPerson({
    required this.name,
    required this.role,
    required this.designation,
    required this.company,
    required this.phone,
    this.companyId,
    this.email = '',
    this.username = '',
    this.marketingCategory = '',
    this.status = '',
    this.managerName = '',
    this.joiningDate,
    this.createdAt,
    this.presentAddress = '',
    this.permanentAddress = '',
    this.bloodGroup = '',
    this.aadhar = '',
    this.bankName = '',
    this.bankAccount = '',
    this.bankIfsc = '',
    this.emergencyName = '',
    this.emergencyPhone = '',
    this.emergencyRelation = '',
    this.emergencyName2 = '',
    this.emergencyPhone2 = '',
    this.emergencyRelation2 = '',
    this.recordId,
    this.active = true,
  });

  final String name;
  final String role;
  final String designation;
  final String company;
  final String phone;
  final int? companyId;
  final String email;
  final String username;
  final String marketingCategory;
  final String status;
  final String managerName;
  final DateTime? joiningDate;
  final DateTime? createdAt;
  final String presentAddress;
  final String permanentAddress;
  final String bloodGroup;
  final String aadhar;
  final String bankName;
  final String bankAccount;
  final String bankIfsc;
  final String emergencyName;
  final String emergencyPhone;
  final String emergencyRelation;
  final String emergencyName2;
  final String emergencyPhone2;
  final String emergencyRelation2;
  final int? recordId;

  /// `is_active` on the user record. Pending accounts are often inactive too.
  final bool active;

  String get searchText =>
      '$name $role $designation $company $phone $email $username'.toLowerCase();
}

class AdminCompany {
  const AdminCompany({
    required this.id,
    required this.name,
    required this.code,
    required this.logoUrl,
    required this.active,
  });

  final int id;
  final String name;
  final String code;
  final String logoUrl;
  final bool active;
}

/// Global branding from `GET /app-settings/`.
class AppBranding {
  const AppBranding({
    required this.name,
    required this.logoUrl,
    required this.faviconUrl,
    required this.primary,
    required this.accent,
    required this.sidebar,
    required this.customCss,
  });

  final String name;
  final String logoUrl;
  final String faviconUrl;
  final String primary;
  final String accent;
  final String sidebar;
  final String customCss;

  factory AppBranding.fromJson(dynamic raw) {
    final map = _map(raw);
    final nested = map['settings'];
    final source = nested is Map ? _map(nested) : map;
    return AppBranding(
      name: _text(source['app_name']),
      logoUrl: _mediaUrl(source['logo_url']) ?? '',
      faviconUrl: _mediaUrl(source['favicon_url']) ?? '',
      primary: _text(source['primary_color']),
      accent: _text(source['accent_color']),
      sidebar: _text(source['sidebar_color']),
      customCss: _text(source['custom_css']),
    );
  }

  /// The website stores `H S% L%` and shows the HEX tab by default.
  static Color? colorOf(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final hex = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(text);
    if (hex != null) {
      return Color(0xFF000000 | int.parse(hex.group(1)!, radix: 16));
    }
    final hsl = RegExp(
      r'^(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)%\s+(\d+(?:\.\d+)?)%',
    ).firstMatch(text);
    if (hsl == null) return null;
    return _hslColor(
      double.parse(hsl.group(1)!) / 360,
      double.parse(hsl.group(2)!) / 100,
      double.parse(hsl.group(3)!) / 100,
    );
  }

  static String labelOf(String raw) {
    final color = colorOf(raw);
    if (color == null) return raw.trim();
    String channel(double value) =>
        (value * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#${channel(color.r)}${channel(color.g)}${channel(color.b)}';
  }
}

Color _hslColor(double hue, double saturation, double lightness) {
  double channel(double p, double q, double t) {
    var turn = t;
    if (turn < 0) turn += 1;
    if (turn > 1) turn -= 1;
    if (turn < 1 / 6) return p + (q - p) * 6 * turn;
    if (turn < 1 / 2) return q;
    if (turn < 2 / 3) return p + (q - p) * (2 / 3 - turn) * 6;
    return p;
  }

  late final double red;
  late final double green;
  late final double blue;
  if (saturation == 0) {
    red = lightness;
    green = lightness;
    blue = lightness;
  } else {
    final q = lightness < 0.5
        ? lightness * (1 + saturation)
        : lightness + saturation - lightness * saturation;
    final p = 2 * lightness - q;
    red = channel(p, q, hue + 1 / 3);
    green = channel(p, q, hue);
    blue = channel(p, q, hue - 1 / 3);
  }
  return Color.from(alpha: 1, red: red, green: green, blue: blue);
}

class AdminStat {
  const AdminStat({required this.label, required this.count});

  final String label;
  final int count;
}

class AseTeammate {
  const AseTeammate({
    required this.name,
    required this.callsToday,
    required this.answeredToday,
    required this.answeredRate,
    required this.conversionsThisWeek,
  });

  final String name;
  final int callsToday;
  final int answeredToday;
  final int answeredRate;
  final int conversionsThisWeek;
}

/// Admin data loaded from eswariconnects.com after sign-in.
class AdminSnapshot {
  const AdminSnapshot({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone = '',
    required this.companies,
    required this.users,
    required this.pendingUsers,
    required this.announcements,
    required this.leaves,
    required this.birthdaysToday,
    required this.birthdaysUpcoming,
    this.birthdays = const [],
    required this.notifications,
    required this.groupCalls,
    required this.groupCallCount,
    this.groupCallRecords = const [],
    required this.aseCalls,
    required this.aseCallCount,
    required this.aseCallStatuses,
    required this.aseConverted,
    required this.asePendingCalls,
    required this.aseOverdue,
    required this.aseLeads,
    required this.aseLeadCount,
    required this.aseLeadStatuses,
    required this.aseEstimatedValue,
    required this.groupLeads,
    required this.groupLeadCount,
    this.groupLeadRecords = const [],
    this.projectRecords = const [],
    required this.hotLeadCount,
    required this.projects,
    required this.projectCount,
    required this.groupTasks,
    required this.groupTaskCount,
    this.groupTaskRecords = const [],
    required this.capitalCalls,
    required this.capitalCallCount,
    this.capitalCallRecords = const [],
    required this.loans,
    required this.loanCount,
    this.loanRecords = const [],
    required this.services,
    required this.serviceCount,
    this.serviceRecords = const [],
    required this.capitalTasks,
    required this.capitalTaskCount,
    this.capitalTaskRecords = const [],
    required this.capitalLeadCount,
    required this.warnings,
    this.companyName = '',
    this.holidays = const [],
    this.holidayEvents = const [],
    this.leaveRequests = const [],
    this.aseTeam = const [],
    this.aseCallRecords = const [],
    this.aseLeadRecords = const [],
    this.aseTaskRecords = const [],
    this.aseFollowUps = 0,
    this.aseTaskCount = 0,
    this.asePendingTasks = 0,
    this.aseActiveTasks = 0,
    this.activity = const [],
    this.activityRecords = const [],
    this.groupActivityRecords = const [],
    this.capitalActivityRecords = const [],
    this.unreadAnnouncementCount = 0,
    this.accountRole = '',
    this.accountUserId,
    this.activityCount = 0,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final List<AdminCompany> companies;
  final List<AdminPerson> users;
  final List<AdminPerson> pendingUsers;
  final List<AdminCard> announcements;
  final List<AdminCard> leaves;
  final List<AdminCard> birthdaysToday;
  final List<AdminCard> birthdaysUpcoming;
  final List<AdminBirthday> birthdays;
  final List<AdminCard> notifications;
  final List<AdminCard> groupCalls;
  final int groupCallCount;
  final List<GroupCall> groupCallRecords;
  final List<AdminCard> aseCalls;
  final int aseCallCount;
  final List<AdminStat> aseCallStatuses;
  final int aseConverted;
  final int asePendingCalls;
  final int aseOverdue;
  final List<AdminCard> aseLeads;
  final int aseLeadCount;
  final List<AdminStat> aseLeadStatuses;
  final int aseEstimatedValue;
  final List<AseTeammate> aseTeam;
  final List<AseCall> aseCallRecords;
  final List<AseLead> aseLeadRecords;
  final List<AseTask> aseTaskRecords;
  final int aseFollowUps;

  int get aseAnswered {
    for (final stat in aseCallStatuses) {
      if (stat.label.toLowerCase() == 'answered') return stat.count;
    }
    return 0;
  }

  final int aseTaskCount;
  final int asePendingTasks;
  final int aseActiveTasks;
  final List<AdminCard> groupLeads;
  final int groupLeadCount;
  final List<GroupLead> groupLeadRecords;
  final List<GroupProject> projectRecords;
  final int hotLeadCount;
  final List<AdminCard> projects;
  final int projectCount;
  final List<AdminCard> groupTasks;
  final int groupTaskCount;
  final List<GroupTask> groupTaskRecords;
  final List<AdminCard> capitalCalls;
  final int capitalCallCount;
  final List<CapitalCall> capitalCallRecords;
  final List<AdminCard> loans;
  final int loanCount;
  final List<CapitalLoan> loanRecords;
  final List<AdminCard> services;
  final int serviceCount;
  final List<CapitalService> serviceRecords;
  final List<AdminCard> capitalTasks;
  final int capitalTaskCount;
  final List<CapitalTask> capitalTaskRecords;
  final int capitalLeadCount;
  final List<String> warnings;
  final String companyName;
  final List<AdminCard> holidays;
  final List<AdminHoliday> holidayEvents;
  final List<AdminLeave> leaveRequests;
  final List<AdminCard> activity;
  final List<AseActivity> activityRecords;
  final List<AseActivity> groupActivityRecords;
  final List<AseActivity> capitalActivityRecords;
  final int unreadAnnouncementCount;
  final String accountRole;
  final int? accountUserId;
  final int activityCount;

  bool get groupBook => companyName == 'Eswari Group';

  bool get isManager => accountRole.toLowerCase() == 'manager';

  List<AdminCard> get bookCalls => groupBook ? groupCalls : aseCalls;
  int get bookCallCount => groupBook ? groupCallCount : aseCallCount;
  List<AdminCard> get bookLeads => groupBook ? groupLeads : aseLeads;
  int get bookLeadCount => groupBook ? groupLeadCount : aseLeadCount;

  int get unreadNotifications =>
      notifications.where((item) => item.status == 'Unread').length;

  int get pendingLeaves =>
      leaves.where((item) => item.status.toLowerCase() == 'pending').length;

  List<AdminPerson> peopleIn(String company) {
    final id = switch (company) {
      'Eswari Group' => 1,
      'ASE Technologies' => 2,
      'Eswari Capital' => 3,
      _ => null,
    };
    return [
      for (final person in users)
        if (_sameCompany(person, company, id)) person,
    ];
  }

  List<AdminCard> tasksIn(int companyId) =>
      groupTasks.where((task) => task.companyId == companyId).toList();

  factory AdminSnapshot.parse({
    required Map<String, dynamic> login,
    required Map<String, dynamic> feeds,
    List<String> warnings = const [],
  }) {
    final user = _map(login['user']);
    final companies = _companies(feeds['companies'] ?? login['companies']);
    final users = _people(feeds['users']);
    final pendingRaw = feeds['pending'];
    final pending = _people(
      pendingRaw is Map ? pendingRaw['users'] : pendingRaw,
    );
    return AdminSnapshot(
      firstName: _text(user['first_name']),
      lastName: _text(user['last_name']),
      email: _text(user['email']),
      phone: _text(user['phone']),
      companies: companies,
      users: users,
      pendingUsers: pending,
      announcements: _rows(feeds['announcements']).map(_announcement).toList(),
      leaves: _rows(feeds['leaves']).map(_leave).toList(),
      birthdaysToday: _rows(feeds['birthdaysToday']).map(_birthday).toList(),
      birthdaysUpcoming: _rows(feeds['birthdaysUpcoming'])
          .map(_birthday)
          .toList(),
      birthdays: _rows(feeds['birthdays']).map(_calendarBirthday).toList(),
      notifications: _rows(feeds['notifications']).map(_notification).toList(),
      groupCalls: [
        for (final item in _rows(feeds['groupCalls']))
          if (GroupCall.inEswariGroup(item)) _groupCall(item),
      ],
      groupCallRecords: [
        for (final item in _rows(feeds['groupCalls']))
          if (GroupCall.inEswariGroup(item)) GroupCall.fromJson(item),
      ],
      groupCallCount: _count(feeds['groupCalls']),
      aseCalls: _rows(feeds['aseCalls']).map(_aseCall).toList(),
      aseCallRecords: _rows(feeds['aseCalls']).map(AseCall.fromJson).toList(),
      aseCallCount: _count(feeds['aseStats'], fallbackKey: 'total') == 0
          ? _count(feeds['aseCalls'])
          : _count(feeds['aseStats'], fallbackKey: 'total'),
      aseCallStatuses: _breakdown(_map(feeds['aseStats'])['by_call_status']),
      aseConverted: _int(_map(feeds['aseStats'])['converted']),
      asePendingCalls: _preferInt(
        _map(feeds['aseStats']),
        'pending',
        'pending_calls',
      ),
      aseOverdue: _count(feeds['aseOverdue']),
      aseLeads: _rows(feeds['aseLeads']).map(_aseLead).toList(),
      aseLeadRecords: _rows(feeds['aseLeads']).map(AseLead.fromJson).toList(),
      aseLeadCount: _count(feeds['aseLeadStats'], fallbackKey: 'total') == 0
          ? _count(feeds['aseLeads'])
          : _count(feeds['aseLeadStats'], fallbackKey: 'total'),
      aseLeadStatuses: _breakdown(_map(feeds['aseLeadStats'])['by_status']),
      aseEstimatedValue: _int(
        _map(feeds['aseLeadStats'])['total_estimated_value'],
      ),
      aseTeam: _aseTeam(feeds['aseTeam']),
      aseTaskRecords: _rows(feeds['aseTasks']).map(AseTask.fromJson).toList(),
      aseFollowUps: _followUpCount(feeds['aseFollowUps']),
      aseTaskCount: _count(feeds['aseTasks']) == 0
          ? _rows(feeds['aseTasks']).length
          : _count(feeds['aseTasks']),
      asePendingTasks: _taskStatus(feeds['aseTasks'], 'pending'),
      aseActiveTasks: _taskStatus(feeds['aseTasks'], 'in_progress'),
      groupLeads: [
        for (final item in _rows(feeds['groupLeads']))
          if (GroupCall.inEswariGroup(item)) _groupLead(item),
      ],
      groupLeadCount: _count(feeds['groupLeads']),
      groupLeadRecords: [
        for (final item in _rows(feeds['groupLeads']))
          if (GroupCall.inEswariGroup(item)) GroupLead.fromJson(item),
      ],
      hotLeadCount: _count(feeds['hotLeads']),
      projects: [
        for (final item in _rows(feeds['projects']))
          if (GroupCall.inEswariGroup(item)) _project(item),
      ],
      projectRecords: [
        for (final item in _rows(feeds['projects']))
          if (GroupCall.inEswariGroup(item) &&
              _intOrNull(item['id']) != null &&
              _text(item['name']).isNotEmpty)
            GroupProject.fromJson(item),
      ],
      projectCount: _count(feeds['projects']),
      groupTasks: [
        for (final item in _rows(feeds['groupTasks']))
          if (GroupCall.inEswariGroup(item)) _groupTask(item),
      ],
      groupTaskCount: _count(feeds['groupTasks']),
      groupTaskRecords: [
        for (final item in _rows(feeds['groupTasks']))
          if (GroupCall.inEswariGroup(item)) GroupTask.fromJson(item),
      ],
      capitalCalls: _rows(feeds['capitalCalls']).map(_capitalCall).toList(),
      capitalCallCount: _count(feeds['capitalCalls']),
      capitalCallRecords: _rows(feeds['capitalCalls'])
          .map(CapitalCall.fromJson)
          .toList(),
      loans: _rows(feeds['loans']).map(_loan).toList(),
      loanCount: _count(feeds['loans']),
      loanRecords: _rows(feeds['loans']).map(CapitalLoan.fromJson).toList(),
      services: _rows(feeds['services']).map(_service).toList(),
      serviceCount: _count(feeds['services']),
      serviceRecords: _rows(feeds['services'])
          .map(CapitalService.fromJson)
          .toList(),
      capitalTasks: _rows(feeds['capitalTasks']).map(_capitalTask).toList(),
      capitalTaskCount: _count(feeds['capitalTasks']),
      capitalTaskRecords: _rows(feeds['capitalTasks'])
          .map(CapitalTask.fromJson)
          .toList(),
      capitalLeadCount: _count(feeds['capitalLeads']),
      warnings: warnings,
      companyName: _text(_map(login['company'])['name']).isEmpty
          ? _text(_map(user['company_info'])['name'])
          : _text(_map(login['company'])['name']),
      holidays: _rows(feeds['holidays']).map(_holiday).toList(),
      holidayEvents: _rows(feeds['holidays']).map(_holidayEvent).toList(),
      leaveRequests: _rows(feeds['leaves']).map(_leaveRequest).toList(),
      activity: _rows(feeds['activity']).map(_activity).toList(),
      activityRecords: _rows(feeds['activity'])
          .map(AseActivity.fromJson)
          .toList(),
      groupActivityRecords: [
        for (final item in _rows(feeds['groupActivity']))
          if (GroupCall.inEswariGroup(item)) AseActivity.fromJson(item),
      ],
      capitalActivityRecords: [
        for (final item in _rows(feeds['capitalActivity']))
          if (_inCompany(item, 3)) AseActivity.fromJson(item),
      ],
      unreadAnnouncementCount: _rows(feeds['unreadAnnouncements']).length,
      accountRole: _label(_text(user['role'])),
      accountUserId: _intOrNull(user['id']),
      activityCount: _count(feeds['activity']),
    );
  }
}

List<Map<String, dynamic>> _rows(dynamic data) {
  final source = data is Map && data['results'] is List
      ? data['results'] as List
      : data is Map && data['users'] is List
      ? data['users'] as List
      : data is List
      ? data
      : const [];
  return [
    for (final item in source)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

int _count(dynamic data, {String fallbackKey = 'count'}) {
  if (data is Map) {
    final value = data[fallbackKey] ?? data['count'];
    if (value is num) return value.toInt();
  }
  if (data is List) return data.length;
  return 0;
}

Map<String, dynamic> _map(dynamic data) =>
    data is Map ? Map<String, dynamic>.from(data) : {};

int _int(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

double _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

/// The website reads `pending` on the ASE call stats. Older payloads only
/// send `pending_calls`, so that remains the fallback.
int _preferInt(Map<String, dynamic> map, String preferred, String fallback) {
  if (map.containsKey(preferred) && map[preferred] != null) {
    return _int(map[preferred]);
  }
  return _int(map[fallback]);
}

int? _intOrNull(dynamic value) {
  if (value is num) return value.toInt();
  if (value == null || '$value'.isEmpty) return null;
  return int.tryParse('$value');
}

String _text(dynamic value) {
  if (value == null) return '';
  return '$value'.trim();
}

String _clip(String value, [int max = 110]) {
  final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= max) return clean;
  return '${clean.substring(0, max).trim()}…';
}

String _label(String raw) {
  final clean = raw.replaceAll('_', ' ').trim();
  if (clean.isEmpty) return '';
  return clean
      .split(RegExp(r'\s+'))
      .map((word) {
        if (word.isEmpty) return word;
        final lower = word.toLowerCase();
        return '${lower[0].toUpperCase()}${lower.substring(1)}';
      })
      .join(' ');
}

String _when(dynamic raw) {
  final text = _text(raw);
  if (text.isEmpty) return '';
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return text;
  return formatFullDate(parsed.toLocal());
}

DateTime? _date(dynamic raw) {
  final text = _text(raw);
  if (text.isEmpty) return null;
  return DateTime.tryParse(text);
}

String _money(dynamic raw) {
  final text = _text(raw).replaceAll(',', '');
  if (text.isEmpty) return '';
  final value = double.tryParse(text);
  if (value == null || value == 0) return '';
  if (value >= 100000) return formatRupees(value.round());
  if (value == value.roundToDouble()) return '₹${value.toInt()}';
  return '₹${value.toStringAsFixed(2)}';
}

String _join(List<String> parts) =>
    parts.where((part) => part.trim().isNotEmpty).join(' · ');

String _person(dynamic detail) {
  if (detail is! Map) return '';
  final name = '${_text(detail['first_name'])} ${_text(detail['last_name'])}'
      .trim();
  if (name.isNotEmpty) return name;
  return _text(detail['name'].toString() == 'null' ? '' : detail['name']);
}

String _secureUrl(String url) {
  if (url.startsWith('http://')) return url.replaceFirst('http://', 'https://');
  return url;
}

/// Project photos arrive as a full URL, a /media path, or a bare media key.
String? _mediaUrl(dynamic raw) {
  var url = _text(raw);
  if (url.isEmpty) return null;
  url = url
      .replaceAll(':8001/media/', '/media/')
      .replaceAll(':8080/media/', '/media/')
      .replaceAll('http://13.205.34.169', 'https://eswariconnects.com');
  if (url.startsWith('//')) url = 'https:$url';
  if (url.startsWith('http://')) url = url.replaceFirst('http://', 'https://');
  if (url.startsWith('/')) return 'https://eswariconnects.com$url';
  if (url.startsWith('https://')) return url;
  return 'https://eswariconnects.com/media/$url';
}

List<AseTeammate> _aseTeam(dynamic data) {
  final source = data is Map && data['employees'] is List
      ? data['employees'] as List
      : _rows(data);
  return [
    for (final item in source)
      if (item is Map)
        AseTeammate(
          name: _text(item['name']).isEmpty
              ? 'Team member'
              : _text(item['name']),
          callsToday: _int(item['calls_today']),
          answeredToday: _int(item['answered_today']),
          answeredRate: item['answered_rate'] is num
              ? (item['answered_rate'] as num).round()
              : _int(item['answered_rate']),
          conversionsThisWeek: _int(item['conversions_this_week']),
        ),
  ];
}

int _followUpCount(dynamic data) {
  if (data is Map) {
    final count = data['count'];
    if (count is num) return count.toInt();
  }
  if (data is List) return data.length;
  final rows = _rows(data);
  return rows.isEmpty ? 0 : rows.length;
}

int _taskStatus(dynamic data, String status) {
  return _rows(data)
      .where((item) => _text(item['status']).toLowerCase() == status)
      .length;
}

List<AdminStat> _breakdown(dynamic raw) {
  if (raw is! Map) return const [];
  final stats = <AdminStat>[];
  for (final entry in raw.entries) {
    final value = entry.value;
    if (value is! Map) continue;
    final count = _int(value['count']);
    final label = _text(value['label']).isEmpty
        ? _label('${entry.key}')
        : _text(value['label']);
    stats.add(AdminStat(label: label, count: count));
  }
  return stats;
}

List<AdminCompany> _companies(dynamic data) {
  return [
    for (final item in _rows(data))
      AdminCompany(
        id: _int(item['id']),
        name: _text(item['name']),
        code: _text(item['code']),
        logoUrl: _secureUrl(_text(item['logo_url'])),
        active: _companyActive(item['is_active']),
      ),
  ];
}

/// The website treats `true`, `"true"`, and `"True"` as active.
bool _companyActive(dynamic value) {
  if (value == true) return true;
  if (value is String && value.toLowerCase() == 'true') return true;
  if (value == false) return false;
  if (value is String && value.toLowerCase() == 'false') return false;
  return true;
}

bool _sameCompany(AdminPerson person, String company, int? id) {
  if (id != null && person.companyId != null) return person.companyId == id;
  return company.isNotEmpty &&
      person.company.toLowerCase() == company.toLowerCase();
}

String _personCompany(Map<String, dynamic> item) {
  final info = item['company_info'];
  if (info is String && info.trim().isNotEmpty) return info.trim();
  for (final source in [info, item['company_detail'], item['company']]) {
    final name = _text(_map(source)['name']);
    if (name.isNotEmpty) return name;
  }
  return '';
}

int? _personCompanyId(Map<String, dynamic> item) {
  final company = item['company'];
  if (company is Map) return _intOrNull(company['id']);
  final direct = _intOrNull(company);
  if (direct != null) return direct;
  return _intOrNull(_map(item['company_info'])['id']) ??
      _intOrNull(_map(item['company_detail'])['id']);
}

List<AdminPerson> _people(dynamic data) {
  return [
    for (final item in _rows(data))
      AdminPerson(
        name:
            '${_text(item['first_name'])} ${_text(item['last_name'])}'
                .trim()
                .isEmpty
            ? _text(item['name'])
            : '${_text(item['first_name'])} ${_text(item['last_name'])}'.trim(),
        role: _label(_text(item['role'])),
        designation: _text(item['designation']),
        company: _personCompany(item),
        companyId: _personCompanyId(item),
        phone: _text(item['phone']),
        email: _text(item['email']),
        username: _text(item['username']),
        recordId: _intOrNull(item['id']),
        marketingCategory: _text(_map(item['team_info'])['marketing_category']),
        status: item['is_active'] == true
            ? 'active'
            : item['pending_approval'] == true
            ? 'pending'
            : 'inactive',
        managerName: _text(item['manager_name']),
        joiningDate: _calendarDay(item['joining_date']),
        createdAt: _date(item['created_at']),
        presentAddress: _text(item['present_address']),
        permanentAddress: _text(item['permanent_address']),
        bloodGroup: _text(item['blood_group']),
        aadhar: _text(item['aadhar_number']),
        bankName: _text(item['bank_name']),
        bankAccount: _text(item['bank_account_number']),
        bankIfsc: _text(item['bank_ifsc']),
        emergencyName: _text(item['emergency_contact1_name']),
        emergencyPhone: _text(item['emergency_contact1_phone']),
        emergencyRelation: _text(item['emergency_contact1_relation']),
        emergencyName2: _text(item['emergency_contact2_name']),
        emergencyPhone2: _text(item['emergency_contact2_phone']),
        emergencyRelation2: _text(item['emergency_contact2_relation']),
        active: item['is_active'] == true,
      ),
  ];
}

class AdminHoliday {
  const AdminHoliday({
    required this.name,
    required this.start,
    required this.end,
    required this.type,
    required this.description,
    required this.recurring,
    this.imageUrl,
    this.id,
    this.companyId,
    this.rawType = '',
  });

  final String name;
  final DateTime? start;
  final DateTime? end;
  final String type;
  final String description;
  final bool recurring;
  final String? imageUrl;
  final int? id;
  final int? companyId;
  final String rawType;

  bool covers(DateTime day) {
    final first = start;
    if (first == null) return false;
    final last = end ?? first;
    final date = DateTime(day.year, day.month, day.day);
    final from = DateTime(first.year, first.month, first.day);
    final to = DateTime(last.year, last.month, last.day);
    return !date.isBefore(from) && !date.isAfter(to);
  }

  int get spanDays {
    final first = start;
    if (first == null) return 1;
    final last = end ?? first;
    final days = DateTime(
      last.year,
      last.month,
      last.day,
    ).difference(DateTime(first.year, first.month, first.day)).inDays;
    return days <= 0 ? 1 : days + 1;
  }
}

AdminHoliday _holidayEvent(Map<String, dynamic> item) {
  final image = _text(item['image']);
  final url = image.isEmpty
      ? null
      : image.startsWith('/')
      ? 'https://eswariconnects.com$image'
      : _secureUrl(image);
  final rawType = _text(item['holiday_type'] ?? item['type']).toLowerCase();
  final type = _label(rawType);
  final company = item['company'];
  return AdminHoliday(
    id: _intOrNull(item['id']),
    companyId: company is Map ? _intOrNull(company['id']) : _intOrNull(company),
    name: _text(item['name']).isEmpty ? 'Holiday' : _text(item['name']),
    start: _calendarDay(
      item['start_date'] ?? item['date'] ?? item['holiday_date'],
    ),
    end: _calendarDay(item['end_date']),
    type: type.isEmpty ? 'Company' : type,
    rawType: rawType.isEmpty ? 'company' : rawType,
    description: _text(item['description']),
    recurring: item['is_recurring'] == true,
    imageUrl: url,
  );
}

AdminCard _holiday(Map<String, dynamic> item) {
  return AdminCard(
    title: _text(item['name']).isEmpty
        ? (_text(item['title']).isEmpty ? 'Holiday' : _text(item['title']))
        : _text(item['name']),
    subtitle: _when(item['date'] ?? item['holiday_date'] ?? item['start_date']),
    status: _label(_text(item['type'] ?? item['holiday_type'])),
  );
}

AdminCard _activity(Map<String, dynamic> item) {
  final action = _label(_text(item['action']));
  final module = _label(_text(item['module']));
  final title = _text(item['title']).isEmpty
      ? _join([action, module])
      : _text(item['title']);
  return AdminCard(
    title: title.isEmpty ? 'Activity' : title,
    subtitle: _join([
      _text(item['actor'] ?? item['user_name']),
      _when(item['created_at'] ?? item['at']),
    ]),
    detail: _clip(
      _text(
        item['details'] ??
            item['message'] ??
            item['target'] ??
            item['description'],
      ),
    ),
  );
}

AdminCard _announcement(Map<String, dynamic> item) {
  final author = _text(item['created_by_name']);
  return AdminCard(
    id: _intOrNull(item['id']),
    title: _text(item['title']).isEmpty ? 'Announcement' : _text(item['title']),
    subtitle: _join([author, _when(item['created_at'])]),
    detail: _text(item['message']),
    status: _label(_text(item['priority'])),
    companyId: _intOrNull(item['company']),
    author: author,
    active: item['is_active'] != false,
    createdAt: _date(item['created_at']),
    expiresAt: _date(item['expires_at']),
    companies: _companyNames(item),
    companyIds: _idList(item['companies']),
    roles: _labels(item['target_roles']),
    documentName: _text(item['document_name']),
  );
}

List<int> _idList(dynamic raw) {
  if (raw is! List) {
    final id = raw is Map ? _intOrNull(raw['id']) : _intOrNull(raw);
    return id == null ? const [] : [id];
  }
  final ids = <int>[];
  for (final item in raw) {
    final id = item is Map ? _intOrNull(item['id']) : _intOrNull(item);
    if (id != null && !ids.contains(id)) ids.add(id);
  }
  return ids;
}

List<String> _companyNames(Map<String, dynamic> item) {
  final names = _names(item['companies_detail'] ?? item['companies']);
  final single = _text(_map(item['company_detail'])['name']);
  if (single.isNotEmpty && !names.contains(single)) names.insert(0, single);
  return names;
}

List<String> _names(dynamic raw) {
  final names = <String>[];
  if (raw is! List) {
    final single = _text(_map(raw)['name']);
    if (single.isNotEmpty) names.add(single);
    return names;
  }
  for (final item in raw) {
    final name = item is Map ? _text(item['name']) : _text(item);
    if (name.isEmpty || int.tryParse(name) != null || names.contains(name)) {
      continue;
    }
    names.add(name);
  }
  return names;
}

List<String> _labels(dynamic raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (_label(_text(item)).isNotEmpty) _label(_text(item)),
  ];
}

class AdminLeave {
  const AdminLeave({
    required this.name,
    required this.role,
    required this.type,
    required this.start,
    required this.end,
    required this.reason,
    required this.status,
    required this.documentUrl,
    required this.rejectionReason,
    this.userId,
    this.id,
    this.rawType = '',
    this.rawStatus = '',
  });

  final String name;
  final String role;
  final String type;
  final int? id;
  final String rawType;
  final String rawStatus;
  final DateTime? start;
  final DateTime? end;
  final String reason;
  final String status;
  final String documentUrl;
  final String rejectionReason;
  final int? userId;

  bool covers(DateTime day) {
    final first = start;
    if (first == null) return false;
    final last = end ?? first;
    final date = DateTime(day.year, day.month, day.day);
    final from = DateTime(first.year, first.month, first.day);
    final to = DateTime(last.year, last.month, last.day);
    return !date.isBefore(from) && !date.isAfter(to);
  }
}

const _leaveTypeLabels = {
  'sick': 'Sick Leave',
  'casual': 'Casual Leave',
  'annual': 'Annual Leave',
  'other': 'Other',
};

AdminLeave _leaveRequest(Map<String, dynamic> item) {
  final rawType = _text(item['leave_type']).toLowerCase();
  final type = _leaveTypeLabels[rawType] ?? _label(rawType);
  final rawStatus = _text(item['status']).toLowerCase();
  final start = _calendarDay(item['start_date']);
  final user = item['user'];
  return AdminLeave(
    id: _intOrNull(item['id']),
    name: _text(item['user_name']).isEmpty
        ? 'Leave request'
        : _text(item['user_name']),
    role: _label(_text(item['user_role'])),
    type: type.isEmpty ? 'Leave' : type,
    rawType: rawType.isEmpty ? 'casual' : rawType,
    start: start,
    end: _calendarDay(item['end_date']) ?? start,
    reason: _text(item['reason']),
    status: _label(rawStatus),
    rawStatus: rawStatus.isEmpty ? 'pending' : rawStatus,
    documentUrl: _text(item['document_url']),
    rejectionReason: _text(item['rejection_reason']),
    userId: user is Map
        ? _intOrNull(user['id'])
        : _intOrNull(user) ?? _intOrNull(item['user_id']),
  );
}

AdminCard _leave(Map<String, dynamic> item) {
  final start = _when(item['start_date']);
  final end = _when(item['end_date']);
  final days = _int(item['duration_days']);
  return AdminCard(
    title: _text(item['user_name']).isEmpty
        ? 'Leave request'
        : _text(item['user_name']),
    subtitle: _join([
      _label(_text(item['leave_type'])),
      start.isEmpty
          ? ''
          : (end.isEmpty || end == start ? start : '$start – $end'),
      days == 0 ? '' : '$days day${days == 1 ? '' : 's'}',
      _text(_map(item['company_detail'])['name']),
    ]),
    detail: _clip(_text(item['reason'])),
    status: _label(_text(item['status'])),
    companyId: _intOrNull(item['company']),
  );
}

class AdminBirthday {
  const AdminBirthday({
    required this.name,
    required this.role,
    required this.company,
    required this.email,
    required this.birthDate,
    required this.age,
    required this.showAge,
    required this.nextBirthday,
    required this.daysUntil,
    required this.today,
    required this.announce,
    this.id,
    this.employeeId,
  });

  final int? id;
  final int? employeeId;
  final String name;
  final String role;
  final String company;
  final String email;
  final DateTime? birthDate;
  final int? age;
  final bool showAge;
  final DateTime? nextBirthday;
  final int daysUntil;
  final bool today;
  final bool announce;

  String get searchText => '$name $email'.toLowerCase();
}

AdminBirthday _calendarBirthday(Map<String, dynamic> item) {
  final name = _text(item['employee_name']);
  final employee = item['employee'];
  return AdminBirthday(
    id: _intOrNull(item['id']),
    employeeId: employee is Map
        ? _intOrNull(employee['id'])
        : _intOrNull(employee) ?? _intOrNull(item['employee_id']),
    name: name.isEmpty ? 'Employee' : name,
    role: _text(item['employee_role']),
    company: _text(item['employee_company']),
    email: _text(item['employee_email']),
    birthDate: _calendarDay(item['birth_date']),
    age: _intOrNull(item['age']),
    showAge: item['show_age'] == true,
    nextBirthday: _calendarDay(item['next_birthday']),
    daysUntil: _int(item['days_until_birthday']),
    today: item['is_birthday_today'] == true,
    announce: item['announce_birthday'] == true,
  );
}

DateTime? _calendarDay(dynamic raw) {
  final text = _text(raw);
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(text);
  if (match != null) {
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }
  final parsed = _date(raw);
  if (parsed == null) return null;
  final local = parsed.toLocal();
  return DateTime(local.year, local.month, local.day);
}

AdminCard _birthday(Map<String, dynamic> item) {
  final name = _text(item['name']).isEmpty
      ? _text(item['user_name']).isEmpty
            ? _person(item)
            : _text(item['user_name'])
      : _text(item['name']);
  return AdminCard(
    title: name.isEmpty ? 'Birthday' : name,
    subtitle: _join([
      _when(item['date'] ?? item['birthday'] ?? item['birth_date']),
      _text(_map(item['company_detail'])['name']),
    ]),
    detail: _text(item['designation']),
  );
}

AdminCard _notification(Map<String, dynamic> item) {
  final read = item['is_read'] == true;
  return AdminCard(
    title: _text(item['title']).isEmpty ? 'Notification' : _text(item['title']),
    subtitle: _when(item['created_at']),
    detail: _clip(_text(item['message'])),
    status: read ? 'Read' : 'Unread',
  );
}

class GroupCall {
  const GroupCall({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.customStatus = '',
    this.assignee = '',
    this.assigneeId,
    this.notes = '',
    this.converted = false,
    this.createdAt,
    this.calledAt,
    this.scheduledAt,
  });

  final int id;
  final String name;
  final String phone;
  final String status;
  final String customStatus;
  final String assignee;
  final int? assigneeId;
  final String notes;
  final bool converted;
  final DateTime? createdAt;
  final DateTime? calledAt;
  final DateTime? scheduledAt;

  String get statusLabel {
    if (status == 'custom' && customStatus.isNotEmpty) return customStatus;
    return _aseStatusLabels[status] ?? _label(status);
  }

  bool calledOn(DateTime day) {
    final at = calledAt?.toLocal();
    if (at == null) return false;
    return at.year == day.year && at.month == day.month && at.day == day.day;
  }

  /// Company 1 is Eswari Group. A row that names no company stays, because the
  /// call request already asks for company 1.
  static bool inEswariGroup(Map<String, dynamic> item) {
    final id =
        _callCompanyId(item['company']) ??
        _callCompanyId(item['company_detail']);
    if (id != null) return id == 1;
    final name = _text(_map(item['company_detail'])['name']);
    if (name.isEmpty) return true;
    return name == 'Eswari Group';
  }

  factory GroupCall.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to'];
    return GroupCall(
      id: _int(item['id']),
      name: _text(item['name']),
      phone: _text(item['phone']),
      status: _text(item['call_status']),
      customStatus: _text(item['custom_call_status']),
      assignee: _text(item['assigned_to_name']),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      notes: _text(item['notes']),
      converted: item['is_converted'] == true,
      createdAt: _date(item['created_at']),
      calledAt: _callMoment(item['call_date']),
      scheduledAt: _date(item['scheduled_date']),
    );
  }
}

int? _callCompanyId(dynamic raw) {
  if (raw is Map) return _intOrNull(raw['id']);
  return _intOrNull(raw);
}

DateTime? _callMoment(dynamic raw) {
  final text = _text(raw);
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) return _calendarDay(text);
  return _date(text);
}

AdminCard _groupCall(Map<String, dynamic> item) {
  final name = _text(item['name']);
  return AdminCard(
    title: name.isEmpty ? 'Unnamed call' : name,
    subtitle: _join([
      _text(item['assigned_to_name']),
      _text(_map(item['company_detail'])['name']),
      _when(item['created_at']),
    ]),
    detail: _clip(_text(item['notes'])),
    status: _label(_text(item['call_status'])),
    companyId: _intOrNull(item['company']),
  );
}

class AseCall {
  const AseCall({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.email = '',
    this.companyName = '',
    this.customStatus = '',
    this.customServices = '',
    this.assignee = '',
    this.assigneeId,
    this.services = const [],
    this.serviceCodes = const [],
    this.notes = '',
    this.converted = false,
    this.createdAt,
    this.scheduledAt,
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String companyName;
  final String status;
  final String customStatus;
  final String customServices;
  final String assignee;
  final int? assigneeId;
  final List<String> services;
  final List<String> serviceCodes;
  final String notes;
  final bool converted;
  final DateTime? createdAt;
  final DateTime? scheduledAt;

  String get statusLabel {
    if (status == 'custom' && customStatus.isNotEmpty) return customStatus;
    return _aseStatusLabels[status] ?? _label(status);
  }

  String get assigneeShort {
    final name = assignee.trim();
    if (name.isEmpty) return 'Unassigned';
    return name.split(RegExp(r'\s+')).first;
  }

  bool overdueAt(DateTime now) {
    final scheduled = scheduledAt;
    if (scheduled == null || status != 'pending') return false;
    return scheduled.isBefore(now);
  }

  factory AseCall.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to'];
    return AseCall(
      id: _int(item['id']),
      name: _text(item['name']),
      phone: _text(item['phone']),
      email: _text(item['email']),
      companyName: _text(item['company_name']),
      status: _text(item['call_status']),
      customStatus: _text(item['custom_call_status']),
      customServices: _text(item['custom_services']),
      assignee: _text(item['assigned_to_name']),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      services: _aseServiceLabelsOf(item),
      serviceCodes: _aseServiceCodes(item),
      notes: _text(item['notes']),
      converted: item['is_converted'] == true,
      createdAt: _date(item['created_at']),
      scheduledAt: _date(item['scheduled_date']),
    );
  }
}

class AseCallLog {
  const AseCallLog({
    required this.status,
    required this.statusLabel,
    required this.by,
    this.at,
    this.notes = '',
  });

  final String status;
  final String statusLabel;
  final String by;
  final DateTime? at;
  final String notes;

  factory AseCallLog.fromJson(Map<String, dynamic> item) {
    final status = _text(item['call_status']);
    final display = _text(item['call_status_display']);
    return AseCallLog(
      status: status,
      statusLabel: display.isNotEmpty
          ? display
          : (_aseStatusLabels[status] ?? _label(status)),
      by: _text(item['called_by_name']),
      at: _date(item['called_at']),
      notes: _text(item['notes']),
    );
  }
}

class AseNote {
  const AseNote({required this.content, this.author = '', this.at});

  final String content;
  final String author;
  final DateTime? at;

  factory AseNote.fromJson(Map<String, dynamic> item) {
    return AseNote(
      content: _text(item['content'] ?? item['note'] ?? item['notes']),
      author: _text(item['author_name']),
      at: _date(item['created_at']),
    );
  }
}

class AseCallDetail {
  const AseCallDetail({this.logs = const [], this.notes = const []});

  final List<AseCallLog> logs;
  final List<AseNote> notes;
}

class AseCallQuery {
  const AseCallQuery({
    this.page = 1,
    this.search = '',
    this.status = 'all',
    this.assignee = 'all',
    this.conversion = 'all',
    this.overdue = false,
    this.from,
    this.to,
    this.followUp,
    this.onDate,
  });

  final int page;
  final String search;
  final String status;
  final String assignee;
  final String conversion;
  final bool overdue;
  final DateTime? from;
  final DateTime? to;
  final DateTime? followUp;
  final DateTime? onDate;

  bool get isOpen =>
      search.trim().isEmpty &&
      status == 'all' &&
      assignee == 'all' &&
      conversion == 'all' &&
      !overdue &&
      from == null &&
      to == null &&
      followUp == null;

  AseCallQuery copyWith({
    int? page,
    String? search,
    String? status,
    String? assignee,
    String? conversion,
    bool? overdue,
    DateTime? from,
    DateTime? to,
    DateTime? followUp,
    DateTime? onDate,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearFollowUp = false,
    bool clearOnDate = false,
  }) {
    return AseCallQuery(
      page: page ?? this.page,
      search: search ?? this.search,
      status: status ?? this.status,
      assignee: assignee ?? this.assignee,
      conversion: conversion ?? this.conversion,
      overdue: overdue ?? this.overdue,
      from: clearFrom ? null : from ?? this.from,
      to: clearTo ? null : to ?? this.to,
      followUp: clearFollowUp ? null : followUp ?? this.followUp,
      onDate: clearOnDate ? null : onDate ?? this.onDate,
    );
  }
}

class AseCallPage {
  const AseCallPage({required this.calls, required this.total});

  final List<AseCall> calls;
  final int total;
}

class AseLead {
  const AseLead({
    required this.id,
    required this.company,
    required this.contact,
    required this.phone,
    required this.status,
    this.email = '',
    this.website = '',
    this.customStatus = '',
    this.priority = '',
    this.industry = '',
    this.services = const [],
    this.budget = '',
    this.projectValue = '',
    this.retainer = '',
    this.companySize = '',
    this.revenue = '',
    this.source = '',
    this.assignee = '',
    this.createdBy = '',
    this.createdById,
    this.followUp,
    this.hasWebsite = false,
    this.hasSocial = false,
    this.seoAgency = '',
    this.goals = '',
    this.notes = '',
    this.createdAt,
    this.serviceCodes = const [],
    this.customServices = '',
    this.budgetRaw = '',
    this.spend = '',
    this.projectValueRaw = '',
    this.retainerRaw = '',
    this.firstContact,
  });

  final int id;
  final String company;
  final String contact;
  final String phone;
  final String email;
  final String website;
  final String status;
  final String customStatus;
  final String priority;
  final String industry;
  final List<String> services;
  final String budget;
  final String projectValue;
  final String retainer;
  final String companySize;
  final String revenue;
  final String source;
  final String assignee;
  final String createdBy;
  final int? createdById;
  final DateTime? followUp;
  final bool hasWebsite;
  final bool hasSocial;
  final String seoAgency;
  final String goals;
  final String notes;
  final DateTime? createdAt;
  final List<String> serviceCodes;
  final String customServices;
  final String budgetRaw;
  final String spend;
  final String projectValueRaw;
  final String retainerRaw;
  final DateTime? firstContact;

  String get title => company.isEmpty ? 'Lead' : company;

  String get statusLabel {
    if (status == 'custom' && customStatus.isNotEmpty) return customStatus;
    return _aseLeadStatusLabels[status] ?? _label(status);
  }

  String get priorityLabel =>
      _aseLeadPriorityLabels[priority] ?? _label(priority);

  factory AseLead.fromJson(Map<String, dynamic> item) {
    final creator = item['created_by'];
    return AseLead(
      id: _int(item['id']),
      company: _text(item['company_name']),
      contact: _text(item['contact_person']),
      phone: _text(item['phone']),
      email: _text(item['email']),
      website: _text(item['website']),
      status: _text(item['status']),
      customStatus: _text(item['custom_status']),
      priority: _text(item['priority']),
      industry: _text(item['industry']),
      services: _aseServiceLabelsOf(item),
      serviceCodes: _aseServiceCodes(item),
      customServices: _text(item['custom_services']),
      budget: _money(item['budget_amount']),
      budgetRaw: _text(item['budget_amount']),
      spend: _text(item['current_marketing_spend']),
      projectValue: _money(item['estimated_project_value']),
      projectValueRaw: _text(item['estimated_project_value']),
      retainer: _money(item['monthly_retainer']),
      retainerRaw: _text(item['monthly_retainer']),
      companySize: _text(item['company_size']),
      revenue: _text(item['annual_revenue']),
      source: _text(item['lead_source']),
      assignee: _text(item['assigned_to_name']),
      createdBy: _text(item['created_by_name']),
      createdById: creator is Map
          ? _intOrNull(creator['id'])
          : _intOrNull(creator),
      followUp: _date(item['next_follow_up']),
      firstContact: _date(item['first_contact_date']),
      hasWebsite: item['has_website'] == true,
      hasSocial: item['has_social_media'] == true,
      seoAgency: _text(item['current_seo_agency']),
      goals: _text(item['marketing_goals']),
      notes: _text(item['notes']),
      createdAt: _date(item['created_at']),
    );
  }
}

class AseLeadQuery {
  const AseLeadQuery({
    this.page = 1,
    this.search = '',
    this.status = 'all',
    this.priority = 'all',
    this.industry = 'all',
    this.createdBy = 'all',
    this.from,
    this.to,
  });

  final int page;
  final String search;
  final String status;
  final String priority;
  final String industry;
  final String createdBy;
  final DateTime? from;
  final DateTime? to;

  bool get isOpen =>
      search.trim().isEmpty &&
      status == 'all' &&
      priority == 'all' &&
      industry == 'all' &&
      createdBy == 'all' &&
      from == null &&
      to == null;

  AseLeadQuery copyWith({
    int? page,
    String? search,
    String? status,
    String? priority,
    String? industry,
    String? createdBy,
    DateTime? from,
    DateTime? to,
    bool clearFrom = false,
    bool clearTo = false,
  }) {
    return AseLeadQuery(
      page: page ?? this.page,
      search: search ?? this.search,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      industry: industry ?? this.industry,
      createdBy: createdBy ?? this.createdBy,
      from: clearFrom ? null : from ?? this.from,
      to: clearTo ? null : to ?? this.to,
    );
  }
}

class AseLeadPage {
  const AseLeadPage({required this.leads, required this.total});

  final List<AseLead> leads;
  final int total;
}

class AseLeadCounts {
  const AseLeadCounts({
    this.fresh = 0,
    this.demos = 0,
    this.presentations = 0,
    this.quotations = 0,
  });

  final int fresh;
  final int demos;
  final int presentations;
  final int quotations;
}

class AseLeadCreator {
  const AseLeadCreator({required this.id, required this.name});

  final int id;
  final String name;

  factory AseLeadCreator.fromJson(Map<String, dynamic> item) {
    final first = _text(item['first_name']);
    final last = _text(item['last_name']);
    final combined = '$first $last'.trim();
    final name = _text(item['name']).isNotEmpty
        ? _text(item['name'])
        : combined.isNotEmpty
        ? combined
        : _text(item['username']);
    return AseLeadCreator(id: _int(item['id']), name: name);
  }
}

const _aseLeadStatusLabels = {
  'new': 'New',
  'demo_done': 'Demo Done',
  'presentation': 'Presentation',
  'quotation': 'Quotation',
  'custom': 'Custom',
};

const _aseLeadPriorityLabels = {
  'low': 'Low',
  'medium': 'Medium',
  'high': 'High',
  'urgent': 'Urgent',
};

const _aseStatusLabels = {
  'pending': 'Pending',
  'answered': 'Answered',
  'not_answered': 'Not Answered',
  'busy': 'Busy',
  'not_interested': 'Not Interested',
  'custom': 'Custom',
};

const _aseServiceLabels = {
  'seo': 'SEO',
  'social_media': 'Social Media Marketing',
  'content_marketing': 'Content Marketing',
  'ppc': 'Pay-Per-Click Advertising',
  'email_marketing': 'Email Marketing',
  'web_design': 'Web Design & Development',
  'branding': 'Branding & Design',
  'analytics': 'Analytics & Reporting',
  'influencer': 'Influencer Marketing',
  'video_marketing': 'Video Marketing',
  'school_management': 'School Management',
  'custom': 'Custom/Other Services',
};

List<String> _aseServiceCodes(Map<String, dynamic> item) {
  final raw = item['service_interests'];
  if (raw is! List) return const [];
  return [
    for (final entry in raw)
      if (_text(entry).isNotEmpty) _text(entry),
  ];
}

List<String> _aseServiceLabelsOf(Map<String, dynamic> item) {
  final custom = _text(item['custom_services']);
  final raw = item['service_interests'];
  if (raw is List && raw.isNotEmpty) {
    return [
      for (final entry in raw)
        if (_text(entry).isNotEmpty)
          _text(entry) == 'custom' && custom.isNotEmpty
              ? custom
              : _aseServiceLabels[_text(entry)] ?? _text(entry),
    ];
  }
  final display = item['service_interests_display'];
  if (display is! List) return const [];
  return display.map(_text).where((entry) => entry.isNotEmpty).toList();
}

AdminCard _aseCall(Map<String, dynamic> item) {
  final interests = item['service_interests_display'];
  final interest = interests is List
      ? interests
            .map((entry) => _text(entry))
            .where((entry) => entry.isNotEmpty)
            .join(', ')
      : '';
  return AdminCard(
    title: _text(item['name']).isEmpty ? 'Unnamed call' : _text(item['name']),
    subtitle: _join([
      _text(item['company_name']),
      _text(item['assigned_to_name']),
      interest,
      _when(item['created_at']),
    ]),
    detail: _clip(_text(item['notes'])),
    status: _label(_text(item['call_status'])),
    companyId: _intOrNull(item['company']),
  );
}

const _capitalInterests = {
  'none': 'Not Decided',
  'loan': 'Loan',
  'gst': 'GST Service',
  'msme': 'MSME Service',
  'itr': 'Income Tax Filing',
};

class CapitalCall {
  const CapitalCall({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.email = '',
    this.companyName = '',
    this.interest = '',
    this.assignee = '',
    this.assigneeId,
    this.notes = '',
    this.converted = false,
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String companyName;
  final String status;
  final String interest;
  final String assignee;
  final int? assigneeId;
  final String notes;
  final bool converted;

  String get statusLabel => _aseStatusLabels[status] ?? _label(status);

  String get interestLabel {
    if (interest.isEmpty) return 'Not Decided';
    return _capitalInterests[interest] ?? _label(interest);
  }

  factory CapitalCall.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to_detail'] ?? item['assigned_to'];
    final named = _text(item['assigned_to_name']);
    return CapitalCall(
      id: _int(item['id']),
      name: _text(item['name']),
      phone: _text(item['phone']),
      email: _text(item['email']),
      companyName: _text(item['company_name']),
      status: _text(item['call_status']),
      interest: _text(item['interest']),
      assignee: named.isNotEmpty ? named : _leadPerson(assigned),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      notes: _text(item['notes']),
      converted: item['is_converted'] == true,
    );
  }
}

AdminCard _capitalCall(Map<String, dynamic> item) {
  return AdminCard(
    title: _text(item['name']).isEmpty ? 'Unnamed call' : _text(item['name']),
    subtitle: _join([
      _label(_text(item['interest'])),
      _text(item['assigned_to_name']),
      _when(item['created_at']),
    ]),
    detail: _clip(_text(item['notes'])),
    status: _label(_text(item['call_status'])),
    companyId: _intOrNull(item['company']),
  );
}

AdminCard _aseLead(Map<String, dynamic> item) {
  final interests = item['service_interests_display'];
  final interest = interests is List
      ? interests
            .map((entry) => _text(entry))
            .where((entry) => entry.isNotEmpty)
            .join(', ')
      : '';
  final contact = _text(item['contact_person']);
  final company = _text(item['company_name']);
  return AdminCard(
    title: contact.isEmpty ? (company.isEmpty ? 'Lead' : company) : contact,
    subtitle: _join([
      company == contact ? '' : company,
      _text(item['assigned_to_name']),
      interest,
      _label(_text(item['priority'])),
    ]),
    detail: _clip(_text(item['notes'])),
    status: _text(item['status_display']).isEmpty
        ? _label(_text(item['status']))
        : _text(item['status_display']),
  );
}

/// Customer-to-lead conversion figures for one date window.
class GroupConversion {
  const GroupConversion({
    required this.totalCustomers,
    required this.convertedCustomers,
    required this.rate,
    required this.converters,
    required this.trend,
  });

  final int totalCustomers;
  final int convertedCustomers;

  /// Percent already scaled the way the website prints it, such as 0.9 for 0.9%.
  final double rate;
  final List<GroupConverter> converters;
  final List<GroupConversionPoint> trend;

  int get pending => totalCustomers - convertedCustomers;

  factory GroupConversion.fromJson({
    required dynamic rate,
    required dynamic users,
    required dynamic trend,
  }) {
    final rateMap = _map(rate);
    final total = _int(rateMap['total_customers']);
    final converted = _int(rateMap['converted_customers']);
    final percent = rateMap['conversion_rate'] == null
        ? (total == 0 ? 0.0 : converted * 100 / total)
        : _double(rateMap['conversion_rate']);
    final userRows = _namedList(users, 'users');
    final converters = [
      for (final item in userRows) GroupConverter.fromJson(item),
    ]..sort((a, b) => b.converted.compareTo(a.converted));
    final trendRows = _namedList(trend, 'trend');
    return GroupConversion(
      totalCustomers: total,
      convertedCustomers: converted,
      rate: percent,
      converters: converters.take(5).toList(),
      trend: [
        for (final item in trendRows) GroupConversionPoint.fromJson(item),
      ],
    );
  }
}

class GroupConverter {
  const GroupConverter({
    required this.name,
    required this.converted,
    required this.customers,
    required this.rate,
  });

  final String name;
  final int converted;
  final int customers;
  final double rate;

  factory GroupConverter.fromJson(Map<String, dynamic> item) {
    final converted = _int(item['converted']);
    final customers = _int(item['total_customers']);
    final rate = item['conversion_rate'] == null
        ? (customers == 0 ? 0.0 : converted * 100 / customers)
        : _double(item['conversion_rate']);
    final name = _text(item['user_name']);
    return GroupConverter(
      name: name.isEmpty ? 'User' : name,
      converted: converted,
      customers: customers,
      rate: rate,
    );
  }
}

class GroupConversionPoint {
  const GroupConversionPoint({required this.day, required this.count});

  final DateTime? day;
  final int count;

  factory GroupConversionPoint.fromJson(Map<String, dynamic> item) {
    return GroupConversionPoint(
      day: _calendarDay(item['date'] ?? item['day']),
      count: _int(item['conversions'] ?? item['count']),
    );
  }
}

/// Cross-company analytics for one website period.
///
/// Periods are `today`, `week`, `month`, `quarter`, and `year`. The page
/// opens on `month`. A year is charted monthly, a quarter weekly, and the
/// other periods daily. Funnel and scorecards always ask for every company
/// and every role, which is what the website sends.
class UnifiedAnalytics {
  const UnifiedAnalytics({
    this.overview,
    this.funnel,
    this.scorecards = const [],
    this.trend,
  });

  static const periods = ['today', 'week', 'month', 'quarter', 'year'];

  static const periodLabels = {
    'today': 'Today',
    'week': 'This Week',
    'month': 'This Month',
    'quarter': 'This Quarter',
    'year': 'This Year',
  };

  final UnifiedOverview? overview;
  final UnifiedFunnel? funnel;
  final List<UnifiedScorecard> scorecards;

  /// Null when the trend call did not return. An empty trend still shows
  /// the chart card.
  final UnifiedTrend? trend;

  static String labelFor(String period) => periodLabels[period] ?? 'This Month';

  static String periodFor(String label) {
    for (final entry in periodLabels.entries) {
      if (entry.value == label) return entry.key;
    }
    return 'month';
  }

  static String granularity(String period) {
    if (period == 'year') return 'monthly';
    if (period == 'quarter') return 'weekly';
    return 'daily';
  }

  factory UnifiedAnalytics.fromParts({
    required dynamic overview,
    required dynamic funnel,
    required dynamic scorecards,
    required dynamic trend,
  }) {
    return UnifiedAnalytics(
      overview: overview == null ? null : UnifiedOverview.fromJson(overview),
      funnel: funnel == null ? null : UnifiedFunnel.fromJson(funnel),
      scorecards: UnifiedScorecard.listFrom(scorecards),
      trend: trend == null ? null : UnifiedTrend.fromJson(trend),
    );
  }
}

class UnifiedOverview {
  const UnifiedOverview({
    required this.group,
    required this.ase,
    required this.capital,
    required this.employees,
    required this.pendingLeaves,
  });

  final UnifiedGroupBlock group;
  final UnifiedAseBlock ase;
  final UnifiedCapitalBlock capital;
  final int employees;
  final int pendingLeaves;

  factory UnifiedOverview.fromJson(dynamic data) {
    final map = _map(data);
    return UnifiedOverview(
      group: UnifiedGroupBlock.fromJson(map['eswari_group']),
      ase: UnifiedAseBlock.fromJson(map['ase_technologies']),
      capital: UnifiedCapitalBlock.fromJson(map['eswari_capital']),
      employees: _int(_map(map['team'])['total_employees']),
      pendingLeaves: _int(_map(map['team'])['pending_leaves']),
    );
  }
}

class UnifiedGroupBlock {
  const UnifiedGroupBlock({
    required this.leadsTotal,
    required this.leadsPeriod,
    required this.leadsHot,
    required this.customersTotal,
    required this.customersPeriod,
  });

  final int leadsTotal;
  final int leadsPeriod;
  final int leadsHot;
  final int customersTotal;
  final int customersPeriod;

  factory UnifiedGroupBlock.fromJson(dynamic data) {
    final map = _map(data);
    return UnifiedGroupBlock(
      leadsTotal: _int(map['leads_total']),
      leadsPeriod: _int(map['leads_period']),
      leadsHot: _int(map['leads_hot']),
      customersTotal: _int(map['customers_total']),
      customersPeriod: _int(map['customers_period']),
    );
  }
}

class UnifiedAseBlock {
  const UnifiedAseBlock({
    required this.leadsTotal,
    required this.leadsPeriod,
    required this.dealsWon,
    required this.revenue,
    required this.pipeline,
  });

  final int leadsTotal;
  final int leadsPeriod;
  final int dealsWon;
  final double revenue;
  final double pipeline;

  factory UnifiedAseBlock.fromJson(dynamic data) {
    final map = _map(data);
    return UnifiedAseBlock(
      leadsTotal: _int(map['leads_total']),
      leadsPeriod: _int(map['leads_period']),
      dealsWon: _int(map['deals_won']),
      revenue: _double(map['revenue']),
      pipeline: _double(map['pipeline_value']),
    );
  }
}

class UnifiedCapitalBlock {
  const UnifiedCapitalBlock({
    required this.customersTotal,
    required this.customersPeriod,
    required this.loansTotal,
    required this.loansDisbursed,
    required this.loanValue,
    required this.servicesCompleted,
  });

  final int customersTotal;
  final int customersPeriod;
  final int loansTotal;
  final int loansDisbursed;
  final double loanValue;
  final int servicesCompleted;

  factory UnifiedCapitalBlock.fromJson(dynamic data) {
    final map = _map(data);
    return UnifiedCapitalBlock(
      customersTotal: _int(map['customers_total']),
      customersPeriod: _int(map['customers_period']),
      loansTotal: _int(map['loans_total']),
      loansDisbursed: _int(map['loans_disbursed']),
      loanValue: _double(map['loan_value_disbursed']),
      servicesCompleted: _int(map['services_completed']),
    );
  }
}

class UnifiedFunnel {
  const UnifiedFunnel({
    required this.hasAse,
    required this.aseStages,
    required this.rates,
    required this.durations,
    required this.hasCapital,
    required this.loans,
    required this.hasGroup,
    required this.groupStages,
    required this.groupRate,
  });

  final bool hasAse;
  final List<UnifiedCount> aseStages;
  final List<UnifiedRate> rates;
  final List<UnifiedDuration> durations;
  final bool hasCapital;
  final List<UnifiedCount> loans;
  final bool hasGroup;
  final List<UnifiedCount> groupStages;
  final double groupRate;

  bool get hasAnything => hasAse || hasCapital || hasGroup;

  factory UnifiedFunnel.fromJson(dynamic data) {
    final map = _map(data);
    final ase = map['ase_technologies'];
    final aseMap = ase is Map ? Map<String, dynamic>.from(ase) : null;
    final capital = map['eswari_capital'];
    final capitalMap = capital is Map
        ? Map<String, dynamic>.from(capital)
        : null;
    final group = map['eswari_group'];
    final groupMap = group is Map ? Map<String, dynamic>.from(group) : null;
    final stages = _map(aseMap?['funnel']);
    final rateMap = aseMap == null ? null : aseMap['conversion_rates'];
    final timeMap = aseMap == null ? null : aseMap['time_in_stage'];
    return UnifiedFunnel(
      hasAse: aseMap != null,
      aseStages: [
        for (final stage in _aseFunnel)
          UnifiedCount(
            label: stage.$2,
            count: _int(_map(stages[stage.$1])['count']),
          ),
      ],
      rates: rateMap is Map
          ? [
              for (final rate in _aseRates)
                UnifiedRate(
                  label: rate.$2,
                  rate: _double(Map<String, dynamic>.from(rateMap)[rate.$1]),
                  highlight: rate.$3,
                ),
            ]
          : const [],
      durations: timeMap is Map
          ? [
              for (final span in _aseDurations)
                UnifiedDuration(
                  label: span.$2,
                  days: _optionalDouble(
                    Map<String, dynamic>.from(timeMap)[span.$1],
                  ),
                  highlight: span.$3,
                ),
            ]
          : const [],
      hasCapital: capitalMap != null,
      loans: _counts(_map(capitalMap?['loan_funnel']), valued: true),
      hasGroup: groupMap != null,
      groupStages: _counts(_map(groupMap?['funnel'])),
      groupRate: _double(groupMap?['conversion_rate']),
    );
  }
}

const _aseFunnel = [
  ('new', 'New'),
  ('qualified', 'Qualified'),
  ('contacted', 'Contacted'),
  ('proposal_sent', 'Proposal'),
  ('negotiating', 'Negotiating'),
  ('won', 'Won'),
];

const _aseRates = [
  ('new_to_qualified', 'New → Qualified', false),
  ('qualified_to_contacted', 'Qualified → Contacted', false),
  ('contacted_to_proposal', 'Contacted → Proposal', false),
  ('proposal_to_won', 'Proposal → Won', false),
  ('overall', 'Overall', true),
];

const _aseDurations = [
  ('new_to_qualified_days', 'New → Qualified', false),
  ('qualified_to_contacted_days', 'Qualified → Contacted', false),
  ('contacted_to_proposal_days', 'Contacted → Proposal', false),
  ('proposal_to_won_days', 'Proposal → Won', false),
  ('total_sales_cycle_days', 'Total Sales Cycle', true),
];

class UnifiedCount {
  const UnifiedCount({
    required this.label,
    required this.count,
    this.amount = 0,
  });

  final String label;
  final int count;
  final double amount;
}

class UnifiedRate {
  const UnifiedRate({
    required this.label,
    required this.rate,
    required this.highlight,
  });

  final String label;
  final double rate;
  final bool highlight;
}

class UnifiedDuration {
  const UnifiedDuration({
    required this.label,
    required this.days,
    required this.highlight,
  });

  final String label;
  final double? days;
  final bool highlight;
}

class UnifiedScorecard {
  const UnifiedScorecard({
    required this.name,
    required this.designation,
    required this.company,
    required this.role,
    required this.leads,
    required this.deals,
    required this.revenue,
    required this.calls,
    required this.tasks,
    required this.score,
  });

  final String name;
  final String designation;
  final String company;
  final String role;
  final int leads;
  final int deals;
  final double revenue;
  final int calls;
  final int tasks;
  final double score;

  String get roleLabel => _insightWords(role);

  static List<UnifiedScorecard> listFrom(dynamic data) {
    final nested = data is Map ? data['scorecards'] : null;
    final rows = nested is List
        ? nested
        : data is List
        ? data
        : const [];
    return [
      for (final item in rows)
        if (item is Map)
          UnifiedScorecard.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  factory UnifiedScorecard.fromJson(Map<String, dynamic> item) {
    final company = item['company'];
    final companyText = company is Map
        ? _text(_map(company)['code']).isNotEmpty
              ? _text(_map(company)['code'])
              : _text(_map(company)['name'])
        : _text(company);
    final code = _text(item['company_code']);
    return UnifiedScorecard(
      name: _text(item['name']),
      designation: _text(item['designation']),
      company: code.isNotEmpty ? code : companyText,
      role: _text(item['role']),
      leads:
          _int(item['eswari_leads_created']) +
          _int(item['ase_leads_created']) +
          _int(item['capital_customers_created']),
      deals: _int(item['ase_deals_won']),
      revenue: _double(item['ase_revenue']),
      calls: _int(item['ase_calls_made']),
      tasks: _int(item['tasks_completed']),
      score: _double(item['total_score']),
    );
  }
}

class UnifiedTrend {
  const UnifiedTrend({required this.leads, required this.revenue});

  final List<UnifiedLeadPoint> leads;
  final List<UnifiedRevenuePoint> revenue;

  factory UnifiedTrend.fromJson(dynamic data) {
    final map = _map(data);
    return UnifiedTrend(
      leads: [
        for (final item in _rows(map['eswari_lead_trend']))
          UnifiedLeadPoint(
            day: _calendarDay(item['date'] ?? item['day']),
            count: _int(item['count']),
          ),
      ],
      revenue: [
        for (final item in _rows(map['ase_revenue_trend']))
          UnifiedRevenuePoint(
            day: _calendarDay(item['date'] ?? item['day']),
            revenue: _double(item['revenue']),
            deals: _int(item['deals']),
          ),
      ],
    );
  }
}

class UnifiedLeadPoint {
  const UnifiedLeadPoint({required this.day, required this.count});

  final DateTime? day;
  final int count;
}

class UnifiedRevenuePoint {
  const UnifiedRevenuePoint({
    required this.day,
    required this.revenue,
    required this.deals,
  });

  final DateTime? day;
  final double revenue;
  final int deals;
}

/// A saved report email. The screen lists these and does not create one.
class InsightSchedule {
  const InsightSchedule({
    required this.name,
    required this.frequency,
    required this.reportType,
    required this.recipients,
    required this.active,
    this.lastSent,
  });

  final String name;
  final String frequency;
  final String reportType;
  final int recipients;
  final bool active;
  final DateTime? lastSent;

  String get summary => '$frequency • $reportType • $recipients recipients';

  static List<InsightSchedule> listFrom(dynamic data) {
    final nested = data is Map ? data['results'] : null;
    final rows = data is List
        ? data
        : nested is List
        ? nested
        : const [];
    return [
      for (final item in rows)
        if (item is Map)
          InsightSchedule.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  factory InsightSchedule.fromJson(Map<String, dynamic> item) {
    final people = item['recipients'];
    return InsightSchedule(
      name: _text(item['name']),
      frequency: _text(item['frequency']),
      reportType: _text(item['report_type']),
      recipients: people is List ? people.length : 0,
      active: item['is_active'] == true,
      lastSent: _insightSent(item['last_sent_at']),
    );
  }
}

List<UnifiedCount> _counts(Map<String, dynamic> funnel, {bool valued = false}) {
  return [
    for (final entry in funnel.entries)
      UnifiedCount(
        label: _insightWords('${entry.key}'),
        count: _int(_map(entry.value)['count']),
        amount: valued ? _double(_map(entry.value)['total_value']) : 0,
      ),
  ];
}

double? _optionalDouble(dynamic value) {
  if (value == null) return null;
  return _double(value);
}

/// First underscore only, then a capital on each word. That is the website's
/// `replace("_"," ")` plus CSS capitalize.
String _insightWords(String key) {
  final spaced = key.replaceFirst('_', ' ');
  return spaced
      .split(' ')
      .map((word) {
        if (word.isEmpty) return word;
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}

DateTime? _insightSent(dynamic raw) {
  final text = _text(raw);
  if (text.isEmpty) return null;
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) return _calendarDay(text);
  return _date(raw)?.toLocal();
}

List<Map<String, dynamic>> _namedList(dynamic data, String key) {
  final nested = data is Map ? data[key] : null;
  final rows = nested is List
      ? nested
      : data is List
      ? data
      : const [];
  return [
    for (final item in rows)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

const _projectStatuses = {
  'pre_launch': 'Pre Launch',
  'launch': 'Launch',
  'under_construction': 'Under Construction',
  'mid_stage': 'Mid Stage',
  'ready_to_go': 'Ready to Move',
};

const _projectTypes = {
  'apartment': 'Apartment',
  'villa': 'Villa',
  'house': 'House',
  'plot': 'Plot',
  'plots': 'Plots',
};

class GroupProject {
  const GroupProject({
    required this.id,
    required this.name,
    this.location = '',
    this.type = '',
    this.status = '',
    this.priceMin = 0,
    this.priceMax = 0,
    this.launchDate,
    this.possessionDate,
    this.amenities = const [],
    this.landmarks = const [],
    this.description = '',
    this.towerDetails = '',
    this.availability = '',
    this.coverUrl,
    this.blueprintUrl,
  });

  final int id;
  final String name;
  final String location;
  final String type;
  final String status;
  final int priceMin;
  final int priceMax;
  final DateTime? launchDate;
  final DateTime? possessionDate;
  final List<String> amenities;
  final List<String> landmarks;
  final String description;
  final String towerDetails;
  final String availability;
  final String? coverUrl;
  final String? blueprintUrl;

  List<String> get photos => [
    if (coverUrl != null) coverUrl!,
    if (blueprintUrl != null && blueprintUrl != coverUrl) blueprintUrl!,
  ];

  String get statusLabel => _projectStatuses[status] ?? _label(status);

  String get typeLabel {
    if (type.isEmpty) return '-';
    return _projectTypes[type] ?? _label(type);
  }

  String get priceLabel {
    if (priceMin <= 0 && priceMax <= 0) return '-';
    if (priceMin <= 0) return _projectRupees(priceMax);
    if (priceMax <= 0) return _projectRupees(priceMin);
    final low = _projectRupees(priceMin);
    final high = _projectRupees(priceMax);
    return low == high ? low : '$low – $high';
  }

  factory GroupProject.fromJson(Map<String, dynamic> item) {
    final name = _text(item['name']);
    return GroupProject(
      id: _int(item['id']),
      name: name.isEmpty ? 'Project' : name,
      location: _text(item['location']),
      type: _text(item['type']),
      status: _text(item['status']),
      priceMin: _projectMoney(
        item['priceMin'] ?? item['price_min'],
        item['budget'],
      ),
      priceMax: _projectMoney(
        item['priceMax'] ?? item['price_max'],
        item['budget'],
      ),
      launchDate: _calendarDay(
        item['launchDate'] ?? item['launch_date'] ?? item['start_date'],
      ),
      possessionDate: _calendarDay(
        item['possessionDate'] ?? item['possession_date'] ?? item['end_date'],
      ),
      amenities: _amenities(item['amenities']),
      landmarks: _amenities(
        item['nearbyLandmarks'] ??
            item['nearby_landmarks'] ??
            item['landmarks'],
      ),
      description: _text(item['description']),
      towerDetails: _text(item['towerDetails'] ?? item['tower_details']),
      availability: _text(item['availability']),
      coverUrl: _mediaUrl(item['coverImage'] ?? item['cover_image']),
      blueprintUrl: _mediaUrl(
        item['blueprintImage'] ?? item['blueprint_image'],
      ),
    );
  }
}

int _projectMoney(dynamic primary, dynamic fallback) {
  final first = _rupees(primary);
  if (first > 0) return first;
  return _rupees(fallback);
}

String _projectRupees(int value) {
  if (value >= 10000000) {
    return '₹${(value / 10000000).toStringAsFixed(1)} Cr';
  }
  if (value >= 100000) {
    return '₹${(value / 100000).toStringAsFixed(1)} L';
  }
  if (value >= 1000) return '₹${(value / 1000).round()}K';
  return '₹$value';
}

List<String> _amenities(dynamic raw) {
  if (raw is List) {
    return [for (final item in raw) _text(item)]
        .where((item) => item.isNotEmpty)
        .toList();
  }
  return _text(raw)
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}

class GroupLead {
  const GroupLead({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.address = '',
    this.requirementType = '',
    this.bhk = '',
    this.budgetMin = 0,
    this.budgetMax = 0,
    this.description = '',
    this.location = '',
    this.source = '',
    this.status = '',
    this.followUp,
    this.createdAt,
    this.updatedAt,
    this.assignee = '',
    this.assigneeId,
    this.createdBy = '',
    this.createdById,
    this.projectIds = const [],
    this.converted = false,
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String requirementType;
  final String bhk;
  final int budgetMin;
  final int budgetMax;
  final String description;
  final String location;
  final String source;
  final String status;
  final DateTime? followUp;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String assignee;
  final int? assigneeId;
  final String createdBy;
  final int? createdById;
  final List<int> projectIds;
  final bool converted;

  String get statusLabel => _label(status).isEmpty ? 'Lead' : _label(status);

  /// The list shows the raw source, capitalized. The detail uses the long name.
  String get sourceShort => source.isEmpty ? 'Direct' : _label(source);

  String get sourceLabel => _leadSources[source] ?? sourceShort;

  String get typeLabel {
    final named = _leadTypes[requirementType];
    if (named != null) return named;
    final label = _label(requirementType);
    return label.isEmpty ? '-' : label;
  }

  String get bhkLabel => bhk.isEmpty ? '-' : '$bhk BHK';

  String get budgetLabel =>
      '${_compactRupees(budgetMin)} - ${_compactRupees(budgetMax)}';

  /// The detail hides a range when either side was left at zero.
  String get budgetDetail => budgetMin > 0 && budgetMax > 0 ? budgetLabel : '-';

  factory GroupLead.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to_detail'] ?? item['assigned_to'];
    final creator = item['created_by_detail'] ?? item['created_by'];
    return GroupLead(
      id: _int(item['id']),
      name: _text(item['name']),
      phone: _text(item['phone']),
      email: _text(item['email']),
      address: _text(item['address']),
      requirementType: _text(item['requirement_type']),
      bhk: _text(item['bhk_requirement']),
      budgetMin: _rupees(item['budget_min']),
      budgetMax: _rupees(item['budget_max']),
      description: _text(item['description']),
      location: _text(item['preferred_location']),
      source: _text(item['source']),
      status: _text(item['status']),
      followUp: _date(item['follow_up_date']),
      createdAt: _date(item['created_at']),
      updatedAt: _date(item['updated_at']),
      assignee: _leadPerson(item['assigned_to_detail']),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      createdBy: _leadPerson(item['created_by_detail']),
      createdById: _creatorId(item),
      projectIds: _projectIds(item),
      converted: item['is_converted'] == true,
    );
  }
}

const _leadSources = {
  'call': 'Phone Call',
  'walk_in': 'Walk In',
  'website': 'Website',
  'referral': 'Referral',
  'customer_conversion': 'Customer Conversion',
};

const _leadTypes = {
  'apartment': 'Apartment',
  'villa': 'Villa',
  'house': 'House',
  'plot': 'Plot',
};

int? _creatorId(Map<String, dynamic> item) {
  final detail = item['created_by_detail'];
  if (detail is Map) {
    final id = _intOrNull(detail['id']);
    if (id != null) return id;
  }
  return _intOrNull(item['created_by']);
}

String _leadPerson(dynamic detail) {
  if (detail is! Map) return '';
  final name = '${_text(detail['first_name'])} ${_text(detail['last_name'])}'
      .trim();
  if (name.isNotEmpty) return name;
  final username = _text(detail['username']);
  if (username.isNotEmpty) return username;
  return _text(detail['name']);
}

int _rupees(dynamic raw) {
  final value = double.tryParse(_text(raw).replaceAll(',', ''));
  if (value == null) return 0;
  return value.round();
}

String _compactRupees(int value) {
  if (value >= 10000000) {
    return '₹${(value / 10000000).toStringAsFixed(1)} Cr';
  }
  if (value >= 100000) return '₹${(value / 100000).round()} L';
  if (value >= 1000) return '₹${(value / 1000).round()}K';
  return '₹$value';
}

List<int> _projectIds(Map<String, dynamic> item) {
  final ids = <int>[];
  void add(dynamic raw) {
    final id = raw is Map ? _intOrNull(raw['id']) : _intOrNull(raw);
    if (id != null && !ids.contains(id)) ids.add(id);
  }

  final many = item['assigned_projects'];
  if (many is List) {
    for (final entry in many) {
      add(entry);
    }
  }
  add(item['assigned_project']);
  return ids;
}

AdminCard _groupLead(Map<String, dynamic> item) {
  final bhk = _text(item['bhk_requirement']);
  final budget = _money(item['budget_max']).isNotEmpty
      ? _money(item['budget_max'])
      : _money(item['budget_min']);
  return AdminCard(
    title: _text(item['name']).isEmpty ? 'Lead' : _text(item['name']),
    subtitle: _join([
      _label(_text(item['requirement_type'])),
      bhk.isEmpty ? '' : '$bhk BHK',
      _text(item['preferred_location']),
      budget,
      _person(item['assigned_to_detail']),
      _when(item['follow_up_date']),
    ]),
    detail: _clip(_text(item['description'])),
    status: _label(_text(item['status'])),
    companyId: _intOrNull(item['company']),
    at: _date(item['follow_up_date']),
    phone: _text(item['phone']),
    email: _text(item['email']),
  );
}

AdminCard _project(Map<String, dynamic> item) {
  final min = _money(item['priceMin']);
  final max = _money(item['priceMax']);
  final price = min.isEmpty
      ? max
      : max.isEmpty || max == min
      ? min
      : '$min – $max';
  final cover = _text(item['cover_image']).isEmpty
      ? _text(item['coverImage'])
      : _text(item['cover_image']);
  return AdminCard(
    title: _text(item['name']).isEmpty ? 'Project' : _text(item['name']),
    subtitle: _join([
      _text(_map(item['company_detail'])['name']),
      _text(item['location']),
      _label(_text(item['type'])),
      price,
      _when(item['launchDate']),
    ]),
    detail: _clip(_text(item['description'])),
    status: _label(_text(item['status'])),
    imageUrl: cover.isEmpty ? null : _secureUrl(cover),
    companyId: _intOrNull(item['company']),
  );
}

const _taskStatuses = {
  'in_progress': 'In Progress',
  'site_visit': 'Site Visit',
  'family_visit': 'Family Visit',
  'perfect_family_visit': 'Perfect Family Visit',
  'completed': 'Completed',
  'rejected': 'Rejected',
};

class GroupTask {
  const GroupTask({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.source,
    required this.requirementType,
    required this.bhk,
    required this.budgetMin,
    required this.budgetMax,
    required this.status,
    required this.projectId,
    required this.projectName,
    required this.visitDate,
    required this.createdAt,
    required this.updatedAt,
    required this.assignee,
    required this.assigneeId,
    required this.description,
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String source;
  final String requirementType;
  final String bhk;
  final int budgetMin;
  final int budgetMax;
  final String status;
  final int? projectId;
  final String projectName;
  final DateTime? visitDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String assignee;
  final int? assigneeId;
  final String description;

  String get statusLabel => _taskStatuses[status] ?? _label(status);

  /// The website capitalizes only the first letter and keeps the underscore.
  String get sourceLabel {
    if (source.isEmpty) return '';
    return '${source[0].toUpperCase()}${source.substring(1)}';
  }

  String get typeLabel {
    final raw = requirementType.isEmpty ? 'apartment' : requirementType;
    return _leadTypes[raw] ?? _label(raw);
  }

  String get bhkLabel {
    final raw = bhk.isEmpty ? '2' : bhk;
    return '$raw BHK';
  }

  String get budgetLabel {
    if (budgetMin <= 0 || budgetMax <= 0) return '-';
    return '${_compactRupees(budgetMin)} - ${_compactRupees(budgetMax)}';
  }

  factory GroupTask.fromJson(Map<String, dynamic> item) {
    final lead = _map(item['lead_detail']);
    final leadName = _text(lead['name']);
    final title = _text(item['title']);
    final project = _map(item['project_detail']);
    final assigned = item['assigned_to_detail'] ?? item['assigned_to'];
    final source = _text(lead['source']);
    return GroupTask(
      id: _int(item['id']),
      name: leadName.isNotEmpty
          ? leadName
          : title.isNotEmpty
          ? title
          : 'Unknown Lead',
      phone: _text(lead['phone']),
      email: _text(lead['email']),
      source: source.isNotEmpty
          ? source
          : lead.isNotEmpty
          ? 'website'
          : '',
      requirementType: _text(lead['requirement_type']),
      bhk: _text(lead['bhk_requirement']),
      budgetMin: _rupees(lead['budget_min']),
      budgetMax: _rupees(lead['budget_max']),
      status: _text(item['status']),
      projectId: _intOrNull(project['id']) ?? _intOrNull(item['project']),
      projectName: _text(project['name']),
      visitDate: _calendarDay(item['due_date']),
      createdAt: _date(item['created_at']),
      updatedAt: _date(item['updated_at']),
      assignee: _taskPerson(item['assigned_to_detail']),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      description: _text(item['description']),
    );
  }
}

String _taskPerson(dynamic detail) {
  final named = _person(detail);
  if (named.isNotEmpty) return named;
  if (detail is Map) return _text(detail['username']);
  return '';
}

AdminCard _groupTask(Map<String, dynamic> item) {
  final project = _text(_map(item['project_detail'])['name']);
  return AdminCard(
    title: _text(item['title']).isEmpty ? 'Task' : _text(item['title']),
    subtitle: _join([
      project,
      _person(item['assigned_to_detail']),
      _label(_text(item['priority'])),
      _when(item['due_date']),
    ]),
    detail: _clip(_text(item['description'])),
    status: _label(_text(item['status'])),
    companyId: _intOrNull(item['company']),
  );
}

const _capitalTaskStatuses = {
  'in_progress': 'In Progress',
  'follow_up': 'Follow Up',
  'document_collection': 'Document Collection',
  'processing': 'Processing',
  'completed': 'Completed',
  'rejected': 'Rejected',
};

const _capitalTaskPriorities = {
  'low': 'Low',
  'medium': 'Medium',
  'high': 'High',
  'urgent': 'Urgent',
};

class CapitalTask {
  const CapitalTask({
    required this.id,
    required this.title,
    required this.status,
    this.description = '',
    this.priority = '',
    this.assignee = '',
    this.assigneeId,
    this.due,
    this.createdAt,
    this.loanId,
    this.loanName = '',
    this.loanPhone = '',
    this.serviceId,
    this.serviceName = '',
    this.serviceType = '',
  });

  final int id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String assignee;
  final int? assigneeId;
  final DateTime? due;
  final DateTime? createdAt;
  final int? loanId;
  final String loanName;
  final String loanPhone;
  final int? serviceId;
  final String serviceName;
  final String serviceType;

  bool get linkedLoan => loanId != null || loanName.isNotEmpty;

  bool get linkedService => serviceId != null || serviceName.isNotEmpty;

  String get statusLabel =>
      _capitalTaskStatuses[status] ??
      (_label(status).isEmpty ? 'Open' : _label(status));

  String get priorityLabel =>
      _capitalTaskPriorities[priority] ?? _label(priority);

  factory CapitalTask.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to_detail'] ?? item['assigned_to'];
    final named = _text(item['assigned_to_name']);
    final loan = item['loan_detail'] ?? item['loan'];
    final service = item['service_detail'] ?? item['service'];
    final loanMap = _map(loan);
    final serviceMap = _map(service);
    return CapitalTask(
      id: _int(item['id']),
      title: _text(item['title']),
      description: _text(item['description']),
      status: _text(item['status']).toLowerCase().replaceAll(' ', '_'),
      priority: _text(item['priority']).toLowerCase(),
      assignee: named.isNotEmpty ? named : _leadPerson(assigned),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      due: _date(item['due_date']),
      createdAt: _date(item['created_at']),
      loanId: loan is Map ? _intOrNull(loanMap['id']) : _intOrNull(loan),
      loanName: _firstText(item['loan_name'], loanMap['applicant_name']),
      loanPhone: _firstText(item['loan_phone'], loanMap['phone']),
      serviceId: service is Map
          ? _intOrNull(serviceMap['id'])
          : _intOrNull(service),
      serviceName: _firstText(item['service_name'], serviceMap['client_name']),
      serviceType: _firstText(
        item['service_type_display'],
        serviceMap['service_type_display'],
      ),
    );
  }
}

AdminCard _capitalTask(Map<String, dynamic> item) {
  return AdminCard(
    title: _text(item['title']).isEmpty ? 'Task' : _text(item['title']),
    subtitle: _join([
      _text(item['assigned_to_name']),
      _label(_text(item['priority'])),
      _when(item['due_date']),
    ]),
    detail: _clip(_text(item['description'])),
    status: _label(_text(item['status'])),
    companyId: _intOrNull(item['company']),
  );
}

const _loanTypes = {
  'personal': 'Personal',
  'business': 'Business',
  'home': 'Home',
  'vehicle': 'Vehicle',
  'education': 'Education',
  'gold': 'Gold',
  'mortgage': 'Mortgage',
  'other': 'Other',
};

const _loanTypeNames = {
  'personal': 'Personal Loan',
  'business': 'Business Loan',
  'home': 'Home Loan',
  'vehicle': 'Vehicle Loan',
  'education': 'Education Loan',
  'gold': 'Gold Loan',
  'mortgage': 'Mortgage Loan',
  'other': 'Other',
};

const _loanStatuses = {
  'inquiry': 'Inquiry',
  'documents_pending': 'Documents Pending',
  'under_review': 'Under Review',
  'approved': 'Approved',
  'disbursed': 'Disbursed',
  'rejected': 'Rejected',
  'closed': 'Closed',
};

class CapitalLoan {
  const CapitalLoan({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.email = '',
    this.address = '',
    this.type = '',
    this.amount,
    this.tenureMonths,
    this.interestRate,
    this.bank = '',
    this.assignee = '',
    this.assigneeId,
    this.createdBy = '',
    this.createdAt,
    this.updatedAt,
    this.notes = '',
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String type;
  final double? amount;
  final int? tenureMonths;
  final double? interestRate;
  final String bank;
  final String status;
  final String assignee;
  final int? assigneeId;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String notes;

  String get typeLabel => _loanTypes[type] ?? _label(type);

  String get typeName => _loanTypeNames[type] ?? _label(type);

  String get statusLabel =>
      _loanStatuses[status] ??
      (_label(status).isEmpty ? 'Loan' : _label(status));

  String get tenureLabel {
    final months = tenureMonths;
    if (months == null || months <= 0) return '';
    final years = months ~/ 12;
    if (years <= 0) return '$months months';
    final unit = years == 1 ? 'year' : 'years';
    return '$months months ($years $unit)';
  }

  String get interestLabel {
    final rate = interestRate;
    if (rate == null || rate == 0) return '';
    var shown = rate.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return '$shown% per annum';
  }

  /// Standard reducing-balance EMI. A missing amount, tenure, or rate skips it.
  double? get monthlyEmi {
    final principal = amount;
    final months = tenureMonths;
    final rate = interestRate;
    if (principal == null || months == null || months <= 0 || rate == null) {
      return null;
    }
    final monthly = rate / 12 / 100;
    if (monthly == 0) return principal / months;
    final growth = math.pow(1 + monthly, months).toDouble();
    return principal * monthly * growth / (growth - 1);
  }

  double? get totalPayment {
    final emi = monthlyEmi;
    final months = tenureMonths;
    if (emi == null || months == null) return null;
    return emi * months;
  }

  double? get totalInterest {
    final payment = totalPayment;
    final principal = amount;
    if (payment == null || principal == null) return null;
    return payment - principal;
  }

  factory CapitalLoan.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to_detail'] ?? item['assigned_to'];
    final named = _text(item['assigned_to_name']);
    final creator = _text(item['created_by_name']);
    final created = item['created_by_detail'] ?? item['created_by'];
    return CapitalLoan(
      id: _int(item['id']),
      name: _text(item['applicant_name']),
      phone: _text(item['phone']),
      email: _text(item['email']),
      address: _text(item['address']),
      type: _text(item['loan_type']).toLowerCase(),
      amount: _loanAmount(item['loan_amount']),
      tenureMonths: _loanMonths(item['tenure_months']),
      interestRate: _loanAmount(item['interest_rate']),
      bank: _text(item['bank_name']),
      status: _text(item['status']).toLowerCase(),
      assignee: named.isNotEmpty ? named : _leadPerson(assigned),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      createdBy: creator.isNotEmpty ? creator : _leadPerson(created),
      createdAt: _date(item['created_at']),
      updatedAt: _date(item['updated_at']),
      notes: _text(item['notes']),
    );
  }
}

double? _loanAmount(dynamic raw) {
  final value = raw is num
      ? raw.toDouble()
      : double.tryParse(_text(raw).replaceAll(',', ''));
  if (value == null || value == 0) return null;
  return value;
}

int? _loanMonths(dynamic raw) {
  final value = raw is num ? raw.toInt() : int.tryParse(_text(raw));
  if (value == null || value <= 0) return null;
  return value;
}

AdminCard _loan(Map<String, dynamic> item) {
  final amount = _money(item['loan_amount']);
  return AdminCard(
    title: _text(item['applicant_name']).isEmpty
        ? 'Loan'
        : _text(item['applicant_name']),
    subtitle: _join([
      _text(item['loan_type_display']).isEmpty
          ? _label(_text(item['loan_type']))
          : _text(item['loan_type_display']),
      amount.isEmpty ? '' : amount,
      _text(item['assigned_to_name']),
      _when(item['created_at']),
    ]),
    detail: _clip(_text(item['notes'])),
    status: _text(item['status_display']).isEmpty
        ? _label(_text(item['status']))
        : _text(item['status_display']),
    companyId: _intOrNull(item['company']),
  );
}

const _aseTaskStatuses = {
  'pending': 'Pending',
  'in_progress': 'In Progress',
  'completed': 'Completed',
  'cancelled': 'Cancelled',
};

const _aseTaskPriorities = {
  'low': 'Low',
  'medium': 'Medium',
  'high': 'High',
  'urgent': 'Urgent',
};

const _aseTaskTypes = {
  'call': 'Call',
  'email': 'Email',
  'meeting': 'Meeting',
  'research': 'Research',
  'proposal': 'Proposal',
  'followup': 'Follow Up',
  'other': 'Other',
};

class AseTask {
  const AseTask({
    required this.id,
    required this.title,
    required this.status,
    this.type = '',
    this.priority = '',
    this.assignee = '',
    this.assigneeId,
    this.company = '',
    this.contact = '',
    this.phone = '',
    this.email = '',
    this.leadStatus = '',
    this.leadPriority = '',
    this.description = '',
    this.createdBy = '',
    this.closedBy = '',
    this.due,
    this.createdAt,
    this.completedAt,
  });

  final int id;
  final String title;
  final String status;
  final String type;
  final String priority;
  final String assignee;
  final int? assigneeId;
  final String company;
  final String contact;
  final String phone;
  final String email;
  final String leadStatus;
  final String leadPriority;
  final String description;
  final String createdBy;
  final String closedBy;
  final DateTime? due;
  final DateTime? createdAt;
  final DateTime? completedAt;

  String get statusLabel =>
      _aseTaskStatuses[status] ??
      (_label(status).isEmpty ? 'Task' : _label(status));

  String get priorityLabel => _aseTaskPriorities[priority] ?? _label(priority);

  String get typeLabel => _aseTaskTypes[type] ?? _label(type);

  String get shortAssignee {
    final name = assignee.trim();
    if (name.isEmpty) return '';
    return name.split(RegExp(r'\s+')).first;
  }

  factory AseTask.fromJson(Map<String, dynamic> item) {
    final lead = _map(item['lead_details']);
    final assigned = item['assigned_to'];
    return AseTask(
      id: _int(item['id']),
      title: _text(item['title']),
      status: _text(item['status']).toLowerCase(),
      type: _text(item['task_type']).toLowerCase(),
      priority: _text(item['priority']).toLowerCase(),
      assignee: _text(item['assigned_to_name']),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      company: _firstText(item['lead_company_name'], lead['company_name']),
      contact: _firstText(item['lead_contact_person'], lead['contact_person']),
      phone: _firstText(item['lead_phone'], lead['phone']),
      email: _text(lead['email']),
      leadStatus: _text(lead['status_display']),
      leadPriority: _text(lead['priority_display']),
      description: _text(item['description']),
      createdBy: _text(item['created_by_name']),
      closedBy: _text(item['closed_by_name']),
      due: _date(item['due_date']),
      createdAt: _date(item['created_at']),
      completedAt: _date(item['completed_at']),
    );
  }
}

String _firstText(dynamic preferred, dynamic fallback) {
  final first = _text(preferred);
  return first.isEmpty ? _text(fallback) : first;
}

class AseActivity {
  const AseActivity({
    required this.id,
    required this.userName,
    required this.module,
    required this.action,
    required this.details,
    this.userId,
    this.at,
  });

  final int id;
  final String userName;
  final String module;
  final String action;
  final String details;
  final int? userId;
  final DateTime? at;

  factory AseActivity.fromJson(Map<String, dynamic> item) {
    return AseActivity(
      id: _int(item['id']),
      userName: _text(item['user_name']).isEmpty
          ? _text(item['actor'])
          : _text(item['user_name']),
      module: _text(item['module']).toLowerCase(),
      action: _text(item['action']).toLowerCase(),
      details: _text(item['details'] ?? item['message'] ?? item['description']),
      userId: _callCompanyId(item['user']) ?? _intOrNull(item['user_id']),
      at: _date(item['created_at'] ?? item['at']),
    );
  }
}

bool _inCompany(Map<String, dynamic> item, int companyId) {
  final id =
      _callCompanyId(item['company']) ?? _callCompanyId(item['company_detail']);
  return id == null || id == companyId;
}

const _serviceTypeNames = {
  'gst_registration': 'GST Registration (New)',
  'gst_filing_monthly': 'GST Return Filing (Monthly)',
  'gst_filing_quarterly': 'GST Return Filing (Quarterly)',
  'gst_amendment': 'GST Amendment / Update',
  'gst_cancellation': 'GST Cancellation',
  'lut_filing': 'LUT Filing (Exports)',
  'eway_bill': 'E-Way Bill Generation',
  'gst_consultation': 'GST Consultation / Advisory',
  'msme_registration': 'MSME / Udyam Registration',
  'msme_certificate': 'MSME Certificate Download',
  'msme_amendment': 'MSME Amendment',
  'itr_filing': 'Income Tax Filing',
  'itr_notice': 'Income Tax Notice',
  'company_registration': 'Company Registration',
  'trademark': 'Trademark Registration',
  'gst_filing': 'GST Filing',
  'income_tax_filing': 'Income Tax Filing',
  'tds_filing': 'TDS Filing',
  'accounting': 'Accounting Services',
};

const _serviceCategories = {
  'gst_registration': 'GST',
  'gst_filing_monthly': 'GST',
  'gst_filing_quarterly': 'GST',
  'gst_amendment': 'GST',
  'gst_cancellation': 'GST',
  'lut_filing': 'GST',
  'eway_bill': 'GST',
  'gst_consultation': 'GST',
  'msme_registration': 'MSME',
  'msme_certificate': 'MSME',
  'msme_amendment': 'MSME',
  'itr_filing': 'ITR',
  'itr_notice': 'ITR',
};

const _serviceStatuses = {
  'inquiry': 'Inquiry',
  'documents_pending': 'Documents Pending',
  'in_progress': 'In Progress',
  'completed': 'Completed',
  'rejected': 'Rejected',
};

const _businessTypes = {
  'proprietorship': 'Proprietorship',
  'partnership': 'Partnership',
  'llp': 'LLP',
  'private_limited': 'Private Limited',
  'public_limited': 'Public Limited',
  'proprietor': 'Proprietor',
  'company': 'Company',
  'other': 'Other',
};

const _incomeSlabs = {
  'below_5l': 'Below ₹5 Lakh',
  '5l_10l': '₹5 Lakh to ₹10 Lakh',
  '10l_25l': '₹10 Lakh to ₹25 Lakh',
  '25l_50l': '₹25 Lakh to ₹50 Lakh',
  'above_50l': 'Above ₹50 Lakh',
  '0_5l': '0 to ₹5 Lakh',
  '10l_18l': '₹10 Lakh to ₹18 Lakh',
  'above_18l': '₹18 Lakh and above',
};

const _turnoverRanges = {
  'below_20l': 'Below ₹20 Lakhs',
  '20l_40l': '₹20L – ₹40L',
  '40l_1cr': '₹40L – ₹1 Cr',
  '1cr_5cr': '₹1 Cr – ₹5 Cr',
  '5cr_10cr': '₹5 Cr – ₹10 Cr',
  'above_10cr': 'Above ₹10 Cr',
  '20l_1cr': '₹20L – ₹1 Cr',
  'above_1cr': 'Above ₹1 Cr',
};

class CapitalService {
  const CapitalService({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.email = '',
    this.businessName = '',
    this.city = '',
    this.type = '',
    this.typeDisplay = '',
    this.financialYear = '',
    this.businessType = '',
    this.fee,
    this.pan = '',
    this.gstin = '',
    this.aadhaar = '',
    this.incomeSlab = '',
    this.turnover = '',
    this.assignee = '',
    this.assigneeId,
    this.createdBy = '',
    this.createdAt,
    this.updatedAt,
    this.notes = '',
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String businessName;
  final String city;
  final String type;
  final String typeDisplay;
  final String status;
  final String financialYear;
  final String businessType;
  final double? fee;
  final String pan;
  final String gstin;
  final String aadhaar;
  final String incomeSlab;
  final String turnover;
  final String assignee;
  final int? assigneeId;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String notes;

  String get category => _serviceCategories[type] ?? 'Other';

  String get typeLabel {
    if (typeDisplay.isNotEmpty) return typeDisplay;
    return _serviceTypeNames[type] ?? _label(type);
  }

  String get statusLabel =>
      _serviceStatuses[status] ??
      (_label(status).isEmpty ? 'Service' : _label(status));

  String get businessTypeLabel =>
      _businessTypes[businessType] ?? _label(businessType);

  String get incomeLabel => _incomeSlabs[incomeSlab] ?? _label(incomeSlab);

  String get turnoverLabel => _turnoverRanges[turnover] ?? _label(turnover);

  factory CapitalService.fromJson(Map<String, dynamic> item) {
    final assigned = item['assigned_to_detail'] ?? item['assigned_to'];
    final named = _text(item['assigned_to_name']);
    final creator = _text(item['created_by_name']);
    final created = item['created_by_detail'] ?? item['created_by'];
    return CapitalService(
      id: _int(item['id']),
      name: _text(item['client_name']),
      phone: _text(item['phone']),
      email: _text(item['email']),
      businessName: _text(item['business_name']),
      city: _text(item['city_state']),
      type: _text(item['service_type']).toLowerCase(),
      typeDisplay: _text(item['service_type_display']),
      status: _text(item['status']).toLowerCase(),
      financialYear: _text(item['financial_year']),
      businessType: _text(item['business_type']).toLowerCase(),
      fee: _loanAmount(item['service_fee']),
      pan: _text(item['pan_number']),
      gstin: _text(item['gstin']),
      aadhaar: _text(item['aadhaar_number']),
      incomeSlab: _text(item['income_slab']),
      turnover: _text(item['turnover_range']),
      assignee: named.isNotEmpty ? named : _leadPerson(assigned),
      assigneeId: assigned is Map
          ? _intOrNull(assigned['id'])
          : _intOrNull(assigned),
      createdBy: creator.isNotEmpty ? creator : _leadPerson(created),
      createdAt: _date(item['created_at']),
      updatedAt: _date(item['updated_at']),
      notes: _text(item['notes']),
    );
  }
}

AdminCard _service(Map<String, dynamic> item) {
  return AdminCard(
    title: _text(item['client_name']).isEmpty
        ? 'Service'
        : _text(item['client_name']),
    subtitle: _join([
      _text(item['service_type_display']).isEmpty
          ? _label(_text(item['service_type']))
          : _text(item['service_type_display']),
      _text(item['city_state']),
      _text(item['assigned_to_name']),
    ]),
    detail: _clip(_text(item['notes'])),
    status: _text(item['status_display']).isEmpty
        ? _label(_text(item['status']))
        : _text(item['status_display']),
    companyId: _intOrNull(item['company']),
  );
}
