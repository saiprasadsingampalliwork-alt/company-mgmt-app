import 'dart:convert';

import 'package:excel/excel.dart' as xl;

/// How a spreadsheet cell becomes a value in the request.
/// [services] splits a comma list into codes plus `custom_services`.
enum ImportKind { text, phone, url, number, integer, date, dateTime, choice, bhk, services }

class ImportColumn {
  const ImportColumn(
    this.key,
    this.label, {
    this.kind = ImportKind.text,
    this.required = false,
    this.aliases = const [],
    this.values = const {},
    this.allowed = const [],
  });

  /// Field name the API expects.
  final String key;
  final String label;
  final ImportKind kind;
  final bool required;

  /// Other header names that mean this column, already normalized.
  final List<String> aliases;

  /// Extra readable choice names, normalized, mapped to the API value.
  final Map<String, String> values;

  /// Server choices. Empty accepts any value.
  final List<String> allowed;
}

/// One screen's import: where it goes and which columns it reads.
class ImportSpec {
  const ImportSpec({
    required this.noun,
    required this.path,
    required this.columns,
    this.listKey,
    this.fileField = 'file',
    this.fileTypeField,
  });

  /// Plural record name for headings, such as “calls”.
  final String noun;
  final String path;
  final List<ImportColumn> columns;

  /// JSON wrapper key. Null means the original file is uploaded instead.
  final String? listKey;
  final String fileField;

  /// Form field that names the upload `csv` or `excel`, when the server asks for one.
  final String? fileTypeField;

  bool get uploadsFile => listKey == null;
}

const maxImportRows = 2000;
const maxImportBytes = 5 * 1024 * 1024;

class ImportPreview {
  const ImportPreview({
    required this.rows,
    required this.lines,
    required this.problems,
    required this.ignoredHeaders,
    required this.totalRows,
  });

  /// Rows ready to send, keyed by API field.
  final List<Map<String, dynamic>> rows;

  /// Sheet row number of each entry in [rows], counting the header as row 1.
  final List<int> lines;

  /// One readable line per row that will not be sent.
  final List<String> problems;
  final List<String> ignoredHeaders;
  final int totalRows;
}

class ImportResult {
  const ImportResult({
    this.imported,
    this.duplicates = 0,
    this.skipped = 0,
    this.errors = const [],
    this.message,
    this.notes = const [],
  });

  /// Null when the server reply has no count the app recognizes.
  final int? imported;
  final int duplicates;
  final int skipped;
  final List<String> errors;
  final String? message;

  /// Lines from the app itself, such as rows that could not be linked.
  final List<String> notes;

  ImportResult withNotes(List<String> extra) => extra.isEmpty
      ? this
      : ImportResult(
          imported: imported,
          duplicates: duplicates,
          skipped: skipped,
          errors: errors,
          message: message,
          notes: [...notes, ...extra],
        );

  factory ImportResult.fromResponse(Object? decoded) {
    if (decoded is! Map) return const ImportResult();
    final summary = decoded['summary'] is Map ? decoded['summary'] as Map : decoded;
    int? count(List<String> keys) {
      for (final source in [summary, decoded]) {
        for (final key in keys) {
          final value = source[key];
          if (value is int) return value;
          if (value is num) return value.toInt();
          if (value is String && int.tryParse(value) != null) return int.parse(value);
          if (value is List) return value.length;
        }
      }
      return null;
    }

    final rawErrors = summary['errors'] ?? decoded['errors'];
    final message = decoded['message'] ?? decoded['detail'];
    return ImportResult(
      imported: count(const [
        'imported',
        'success_count',
        'created',
        'created_count',
        'imported_count',
        'count',
      ]),
      duplicates: count(const ['duplicates', 'duplicate_count']) ?? 0,
      skipped: count(const ['skipped', 'skipped_count']) ?? 0,
      errors: [
        if (rawErrors is List)
          for (final error in rawErrors) _errorLine(error),
      ],
      message: message is String && message.trim().isNotEmpty ? message.trim() : null,
    );
  }
}

/// What happened to one import. [result] is null when the request failed.
class ImportOutcome {
  const ImportOutcome({this.result, this.error, this.refreshed = true});

  final ImportResult? result;
  final String? error;

  /// False when the import was sent but the following reload failed.
  final bool refreshed;
}

String _errorLine(Object? error) {
  if (error is! Map) return '$error';
  final row = error['row'] ?? error['row_number'] ?? error['line'];
  final text =
      error['error'] ?? error['message'] ?? error['detail'] ?? error['reason'];
  final phone = error['phone'];
  final who = error['assigned_to'] ?? error['existing_employee'] ?? error['added_by'];
  final parts = <String>[
    if (row != null) 'Row $row',
    if (phone != null && '$phone'.isNotEmpty) '$phone',
  ];
  final detail = [
    if (text != null) '$text' else jsonEncode(error),
    if (who != null && '$who'.isNotEmpty) '($who)',
  ].join(' ');
  return parts.isEmpty ? detail : '${parts.join(' · ')}: $detail';
}

/// Reads the first sheet of an .xlsx file, or a .csv file, as text cells.
List<List<String>> readSheet(List<int> bytes, String filename) {
  final name = filename.toLowerCase();
  if (name.endsWith('.csv')) {
    return parseCsv(utf8.decode(bytes, allowMalformed: true));
  }
  if (name.endsWith('.xlsx')) {
    final xl.Excel book;
    try {
      book = xl.Excel.decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('That Excel file could not be read.');
    }
    for (final sheet in book.tables.values) {
      final rows = [
        for (final row in sheet.rows) [for (final cell in row) _cellText(cell?.value)],
      ];
      if (rows.any((row) => row.any((cell) => cell.isNotEmpty))) return rows;
    }
    return const [];
  }
  throw const FormatException('Choose a .csv or .xlsx file.');
}

String _cellText(xl.CellValue? value) {
  return switch (value) {
    null => '',
    xl.DoubleCellValue(value: final number) =>
      number == number.truncateToDouble() && number.abs() < 1e15
          ? number.toInt().toString()
          : number.toString(),
    xl.DateCellValue(:final year, :final month, :final day) => _isoDay(year, month, day),
    xl.DateTimeCellValue(:final year, :final month, :final day, :final hour, :final minute) =>
      hour == 0 && minute == 0
          ? _isoDay(year, month, day)
          : '${_isoDay(year, month, day)} ${_two(hour)}:${_two(minute)}',
    _ => value.toString().trim(),
  };
}

/// Rewrites checked rows as a CSV whose headers are the API keys, so the
/// server's reader finds `phone` even when the sheet said “Phone Number”.
List<int> importCsv(ImportSpec spec, List<Map<String, dynamic>> rows) {
  String cell(Object? value) {
    final text = value == null ? '' : '$value';
    return text.contains(RegExp(r'[",\r\n]')) ? '"${text.replaceAll('"', '""')}"' : text;
  }

  final keys = [for (final column in spec.columns) column.key];
  final lines = [
    keys.join(','),
    for (final row in rows) [for (final key in keys) cell(row[key])].join(','),
  ];
  return utf8.encode('${lines.join('\r\n')}\r\n');
}

/// RFC 4180 CSV: quoted fields, doubled quotes, and CRLF or LF line ends.
List<List<String>> parseCsv(String text) {
  var source = text;
  if (source.startsWith('\uFEFF')) source = source.substring(1);
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var index = 0; index < source.length; index++) {
    final char = source[index];
    if (quoted) {
      if (char == '"') {
        if (index + 1 < source.length && source[index + 1] == '"') {
          field.write('"');
          index++;
        } else {
          quoted = false;
        }
      } else {
        field.write(char);
      }
      continue;
    }
    switch (char) {
      case '"':
        quoted = true;
      case ',':
        row.add(field.toString().trim());
        field.clear();
      case '\r':
        break;
      case '\n':
        row.add(field.toString().trim());
        field.clear();
        rows.add(row);
        row = <String>[];
      default:
        field.write(char);
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString().trim());
    rows.add(row);
  }
  return rows;
}

/// The form [prepareImport] compares names in, for building lookups.
String importKey(String text) => _normalize(text);

String _normalize(String text) {
  return text
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
}

/// Template headers carry hints such as `Name*` or `Status (new/hot/...)`.
String _header(String text) {
  return _normalize(text.replaceAll(RegExp(r'\(.*?(\)|$)'), '').replaceAll('*', ''));
}

/// Matches headers to [spec] columns and converts each row.
/// [lookups] turns names into ids for a column, keyed by normalized name.
ImportPreview prepareImport(
  ImportSpec spec,
  List<List<String>> table, {
  Map<String, Map<String, int>> lookups = const {},
}) {
  final filled = [
    for (final row in table)
      if (row.any((cell) => cell.trim().isNotEmpty)) row,
  ];
  if (filled.isEmpty) {
    throw const FormatException('The file is empty.');
  }
  final headers = filled.first;
  final positions = <ImportColumn, int>{};
  final ignored = <String>[];
  for (var index = 0; index < headers.length; index++) {
    final header = _header(headers[index]);
    if (header.isEmpty) continue;
    ImportColumn? match;
    for (final column in spec.columns) {
      if (positions.containsKey(column)) continue;
      if (column.key == header ||
          _normalize(column.label) == header ||
          column.aliases.contains(header)) {
        match = column;
        break;
      }
    }
    if (match == null) {
      ignored.add(headers[index].trim());
    } else {
      positions[match] = index;
    }
  }
  final missing = [
    for (final column in spec.columns)
      if (column.required && !positions.containsKey(column)) column.label,
  ];
  if (missing.isNotEmpty) {
    throw FormatException(
      'The first row needs a column for ${_join(missing)}.',
    );
  }
  final body = filled.skip(1).toList();
  if (body.isEmpty) {
    throw const FormatException('The file has column names but no rows.');
  }
  if (body.length > maxImportRows) {
    throw FormatException(
      'The file has ${body.length} rows. Split it into files of $maxImportRows rows or fewer.',
    );
  }
  final rows = <Map<String, dynamic>>[];
  final lines = <int>[];
  final problems = <String>[];
  for (var index = 0; index < body.length; index++) {
    final line = index + 2;
    final cells = body[index];
    final record = <String, dynamic>{};
    String? problem;
    for (final entry in positions.entries) {
      final column = entry.key;
      final raw = entry.value < cells.length ? cells[entry.value].trim() : '';
      if (raw.isEmpty) {
        if (column.required) {
          problem ??= 'Row $line: ${column.label} is empty.';
        }
        continue;
      }
      if (column.kind == ImportKind.services) {
        final (codes, custom) = _services(column, raw);
        record[column.key] = codes;
        if (custom.isNotEmpty) record['custom_services'] = custom;
        continue;
      }
      final value = _convert(column, raw) ?? lookups[column.key]?[_normalize(raw)];
      if (value == null) {
        final expected = lookups.containsKey(column.key)
            ? 'a number or a known name'
            : _expected(column.kind);
        problem ??= 'Row $line: ${column.label} “$raw” is not $expected.';
        continue;
      }
      if (column.allowed.isNotEmpty && !column.allowed.contains(value)) {
        problem ??=
            'Row $line: ${column.label} “$raw” is not one of ${column.allowed.join(', ')}.';
        continue;
      }
      record[column.key] = value;
    }
    if (problem != null) {
      problems.add(problem);
    } else {
      rows.add(record);
      lines.add(line);
    }
  }
  return ImportPreview(
    rows: rows,
    lines: lines,
    problems: problems,
    ignoredHeaders: ignored,
    totalRows: body.length,
  );
}

Object? _convert(ImportColumn column, String raw) {
  switch (column.kind) {
    case ImportKind.text:
      return raw;
    case ImportKind.phone:
      final phone = raw.endsWith('.0') ? raw.substring(0, raw.length - 2) : raw;
      return phone.replaceAll(RegExp(r'\s+'), ' ');
    case ImportKind.url:
      return raw.contains('://') ? raw : 'https://$raw';
    case ImportKind.number:
      return num.tryParse(raw.replaceAll(RegExp(r'[,\s₹$]'), ''));
    case ImportKind.integer:
      final number = num.tryParse(raw.replaceAll(RegExp(r'[,\s]'), ''));
      if (number == null || number != number.truncate()) return null;
      return number.toInt();
    case ImportKind.date:
      return importDate(raw);
    case ImportKind.dateTime:
      return importDateTime(raw);
    case ImportKind.choice:
      final value = _normalize(raw);
      return column.values[value] ?? value;
    case ImportKind.bhk:
      final value = _normalize(raw).replaceAll(RegExp(r'_?bhk$'), '');
      return value == '5_' || value == '5_plus' ? '5+' : value;
    case ImportKind.services:
      return null;
  }
}

/// Known services become codes. Anything else is kept as custom text.
(List<String>, String) _services(ImportColumn column, String raw) {
  final codes = <String>[];
  final custom = <String>[];
  for (final part in raw.split(RegExp(r'[,;]'))) {
    final item = part.trim();
    if (item.isEmpty) continue;
    final normalized = _normalize(item);
    final code = column.values[normalized] ?? normalized;
    if (column.allowed.contains(code) && code != 'custom') {
      if (!codes.contains(code)) codes.add(code);
    } else if (code != 'custom') {
      custom.add(item);
    }
  }
  if (custom.isNotEmpty) codes.add('custom');
  return (codes, custom.join(', '));
}

String _expected(ImportKind kind) {
  return switch (kind) {
    ImportKind.number => 'a number',
    ImportKind.integer => 'a whole number',
    ImportKind.date || ImportKind.dateTime => 'a date',
    _ => 'valid',
  };
}

/// A day, or a day and time. A time is sent with this device's UTC offset.
String? importDateTime(String raw) {
  final text = raw.trim();
  final iso = RegExp(
    r'^(\d{4})-(\d{1,2})-(\d{1,2})[ T](\d{1,2}):(\d{2})',
  ).firstMatch(text);
  final dayFirst = RegExp(
    r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})[ T](\d{1,2}):(\d{2})',
  ).firstMatch(text);
  final parts = iso != null
      ? [iso[1], iso[2], iso[3], iso[4], iso[5]]
      : dayFirst != null
      ? [dayFirst[3], dayFirst[2], dayFirst[1], dayFirst[4], dayFirst[5]]
      : null;
  if (parts != null) {
    final [year, month, day, hour, minute] = [for (final part in parts) int.parse(part!)];
    if (_checkedDay(year, month, day) == null || hour > 23 || minute > 59) return null;
    return _withOffset(DateTime(year, month, day, hour, minute));
  }
  final serial = num.tryParse(text);
  if (serial != null && serial != serial.floor() && serial >= 20000 && serial < 80000) {
    final day = DateTime.utc(1899, 12, 30).add(Duration(days: serial.floor()));
    final minutes = ((serial - serial.floor()) * 24 * 60).round();
    return _withOffset(
      DateTime(day.year, day.month, day.day).add(Duration(minutes: minutes)),
    );
  }
  return importDate(text);
}

String _withOffset(DateTime local) {
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = _two(offset.inHours.abs());
  final minutes = _two(offset.inMinutes.abs() % 60);
  return '${_isoDay(local.year, local.month, local.day)}'
      'T${_two(local.hour)}:${_two(local.minute)}:00$sign$hours:$minutes';
}

String _two(int value) => value.toString().padLeft(2, '0');

/// A calendar day as `YYYY-MM-DD`. Accepts ISO, day-first, and Excel serial days.
String? importDate(String raw) {
  final text = raw.trim();
  final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(text);
  if (iso != null) {
    return _checkedDay(int.parse(iso[1]!), int.parse(iso[2]!), int.parse(iso[3]!));
  }
  final dayFirst = RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})$').firstMatch(text);
  if (dayFirst != null) {
    return _checkedDay(
      int.parse(dayFirst[3]!),
      int.parse(dayFirst[2]!),
      int.parse(dayFirst[1]!),
    );
  }
  final serial = num.tryParse(text);
  if (serial != null && serial >= 20000 && serial < 80000) {
    final day = DateTime.utc(1899, 12, 30).add(Duration(days: serial.floor()));
    return _isoDay(day.year, day.month, day.day);
  }
  return null;
}

String? _checkedDay(int year, int month, int day) {
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return _isoDay(year, month, day);
}

String _isoDay(int year, int month, int day) {
  final mm = month.toString().padLeft(2, '0');
  final dd = day.toString().padLeft(2, '0');
  return '$year-$mm-$dd';
}

String _join(List<String> items) {
  if (items.length <= 1) return items.join();
  return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
}

// Columns follow the website's sample templates for each screen.
// `allowed` lists mirror the enums in eswari-crm-openapi.yml.

const _phoneAliases = [
  'phone_number',
  'mobile',
  'mobile_number',
  'contact_number',
  'phone_no',
];
const _callStatuses = ['pending', 'answered', 'not_answered', 'busy', 'not_interested', 'custom'];
const _priorities = ['low', 'medium', 'high', 'urgent'];
const _requirementTypes = ['villa', 'apartment', 'house', 'plot'];
const _bhks = ['1', '2', '3', '4', '5+'];

const _phone = ImportColumn(
  'phone',
  'Phone',
  kind: ImportKind.phone,
  required: true,
  aliases: _phoneAliases,
);
const _email = ImportColumn('email', 'Email', aliases: ['email_address']);
const _notes = ImportColumn('notes', 'Notes', aliases: ['note', 'remarks']);
const _callStatus = ImportColumn(
  'call_status',
  'Call status',
  kind: ImportKind.choice,
  aliases: ['status'],
  allowed: _callStatuses,
);
const _aseServices = ImportColumn(
  'service_interests',
  'Services',
  kind: ImportKind.services,
  aliases: ['service_interests', 'service'],
  allowed: [
    'seo',
    'social_media',
    'content_marketing',
    'ppc',
    'email_marketing',
    'web_design',
    'branding',
    'analytics',
    'influencer',
    'video_marketing',
    'school_management',
    'custom',
  ],
  values: {
    'social_media_marketing': 'social_media',
    'pay_per_click_advertising': 'ppc',
    'pay_per_click': 'ppc',
    'web_design_development': 'web_design',
    'web_development': 'web_design',
    'branding_design': 'branding',
    'analytics_reporting': 'analytics',
    'influencer_marketing': 'influencer',
    'custom_other_services': 'custom',
  },
);

/// ASE calls template: Name*, Phone*, Email, Company Name, Services, Notes,
/// Scheduled Date.
const aseCallImport = ImportSpec(
  noun: 'calls',
  path: '/ase/customers/bulk_import/',
  listKey: 'customers',
  columns: [
    ImportColumn('name', 'Name', required: true, aliases: ['contact_name', 'customer_name']),
    _phone,
    _email,
    ImportColumn('company_name', 'Company name', aliases: ['company', 'business']),
    _aseServices,
    _notes,
    ImportColumn(
      'scheduled_date',
      'Scheduled date',
      kind: ImportKind.dateTime,
      aliases: ['follow_up_date', 'follow_up'],
    ),
    _callStatus,
  ],
);

/// ASE leads template: Company Name, Contact Person, Email, Phone, Website,
/// Industry, Services, Budget, Status, Priority, Marketing Goals, Notes.
const aseLeadImport = ImportSpec(
  noun: 'leads',
  path: '/ase-leads/bulk_import/',
  listKey: 'leads',
  columns: [
    ImportColumn('company_name', 'Company name', aliases: ['company', 'business']),
    ImportColumn('contact_person', 'Contact person', aliases: ['name', 'contact_name']),
    _email,
    _phone,
    ImportColumn('website', 'Website', kind: ImportKind.url, aliases: ['url']),
    ImportColumn(
      'industry',
      'Industry',
      kind: ImportKind.choice,
      allowed: [
        'technology',
        'healthcare',
        'finance',
        'retail',
        'real_estate',
        'education',
        'hospitality',
        'manufacturing',
        'professional_services',
        'non_profit',
        'automotive',
        'food_beverage',
        'fashion',
        'sports_fitness',
        'entertainment',
        'other',
      ],
      values: {
        'retail_e_commerce': 'retail',
        'hospitality_tourism': 'hospitality',
        'food_and_beverage': 'food_beverage',
        'fashion_beauty': 'fashion',
        'sports_and_fitness': 'sports_fitness',
        'entertainment_media': 'entertainment',
        'nonprofit': 'non_profit',
      },
    ),
    _aseServices,
    ImportColumn('budget_amount', 'Budget'),
    ImportColumn(
      'status',
      'Status',
      kind: ImportKind.choice,
      allowed: ['new', 'demo_done', 'presentation', 'quotation', 'custom'],
      values: {'new_lead': 'new'},
    ),
    ImportColumn('priority', 'Priority', kind: ImportKind.choice, allowed: _priorities),
    ImportColumn('marketing_goals', 'Marketing goals', aliases: ['goals']),
    _notes,
  ],
);

/// Eswari Group calls: the server reads the file. Template: Phone Number, Name.
const groupCallImport = ImportSpec(
  noun: 'calls',
  path: '/customers/import/',
  fileTypeField: 'import_type',
  columns: [
    _phone,
    ImportColumn('name', 'Name', aliases: ['contact_name', 'customer_name']),
  ],
);

/// Eswari Group leads template: Name*, Phone*, Email, Address, Requirement Type,
/// BHK, Budget Min, Budget Max, Preferred Location, Source, Status,
/// Follow-up Date, Description.
const groupLeadImport = ImportSpec(
  noun: 'leads',
  path: '/leads/bulk_import/',
  listKey: 'leads',
  columns: [
    ImportColumn('name', 'Name', required: true, aliases: ['full_name', 'lead_name']),
    _phone,
    _email,
    ImportColumn('address', 'Address'),
    ImportColumn(
      'requirement_type',
      'Requirement type',
      kind: ImportKind.choice,
      aliases: ['requirement'],
      allowed: _requirementTypes,
      values: {'plots': 'plot', 'apartments': 'apartment', 'villas': 'villa'},
    ),
    ImportColumn('bhk_requirement', 'BHK', kind: ImportKind.bhk, allowed: _bhks),
    ImportColumn(
      'budget_min',
      'Budget min',
      kind: ImportKind.number,
      aliases: ['min_budget', 'minimum_budget'],
    ),
    ImportColumn(
      'budget_max',
      'Budget max',
      kind: ImportKind.number,
      aliases: ['max_budget', 'maximum_budget'],
    ),
    ImportColumn('preferred_location', 'Preferred location', aliases: ['location']),
    ImportColumn(
      'source',
      'Source',
      kind: ImportKind.choice,
      aliases: ['lead_source'],
      values: {'phone_call': 'call', 'phone': 'call', 'walkin': 'walk_in'},
    ),
    ImportColumn(
      'status',
      'Status',
      kind: ImportKind.choice,
      allowed: ['new', 'hot', 'warm', 'cold', 'not_interested', 'reminder'],
    ),
    ImportColumn(
      'follow_up_date',
      'Follow-up date',
      kind: ImportKind.dateTime,
      aliases: ['follow_up', 'followup_date'],
    ),
    ImportColumn('description', 'Description', aliases: ['notes']),
  ],
);

/// Eswari Group tasks template: Lead Name*, Lead Phone*, Lead Email,
/// Requirement Type, BHK, Project ID*, Status, Next Action Date, Notes.
/// The documented body has no lead fields; they are sent as `lead_*` keys.
const groupTaskImport = ImportSpec(
  noun: 'tasks',
  path: '/tasks/bulk_import/',
  listKey: 'tasks',
  columns: [
    ImportColumn('title', 'Lead name', required: true, aliases: ['title', 'task', 'name']),
    ImportColumn(
      'lead_phone',
      'Lead phone',
      kind: ImportKind.phone,
      required: true,
      aliases: ['phone', ..._phoneAliases],
    ),
    ImportColumn('lead_email', 'Lead email', aliases: ['email']),
    ImportColumn(
      'requirement_type',
      'Requirement type',
      kind: ImportKind.choice,
      aliases: ['requirement'],
      allowed: _requirementTypes,
      values: {'plots': 'plot', 'apartments': 'apartment', 'villas': 'villa'},
    ),
    ImportColumn('bhk_requirement', 'BHK', kind: ImportKind.bhk, allowed: _bhks),
    ImportColumn(
      'project_id',
      'Project ID',
      kind: ImportKind.integer,
      required: true,
      aliases: ['project', 'project_name'],
    ),
    ImportColumn(
      'status',
      'Status',
      kind: ImportKind.choice,
      allowed: [
        'in_progress',
        'site_visit',
        'family_visit',
        'perfect_family_visit',
        'completed',
        'rejected',
      ],
      values: {'perfect_f_visit': 'perfect_family_visit'},
    ),
    ImportColumn(
      'due_date',
      'Next action date',
      kind: ImportKind.dateTime,
      aliases: ['due_date', 'due', 'next_action'],
    ),
    ImportColumn('description', 'Notes', aliases: ['description', 'note']),
    ImportColumn('priority', 'Priority', kind: ImportKind.choice, allowed: _priorities),
    ImportColumn('lead_id', 'Lead ID', kind: ImportKind.integer),
    ImportColumn(
      'assigned_to_id',
      'Assigned to ID',
      kind: ImportKind.integer,
      aliases: ['assigned_to', 'employee_id'],
    ),
  ],
);

/// Eswari Capital calls template: Name, Phone, Email, Company, Call Status,
/// Interested In, Notes.
const capitalCallImport = ImportSpec(
  noun: 'calls',
  path: '/capital/customers/bulk_import/',
  listKey: 'customers',
  columns: [
    ImportColumn('name', 'Name', aliases: ['contact_name', 'customer_name']),
    _phone,
    _email,
    ImportColumn('company_name', 'Company', aliases: ['business']),
    _callStatus,
    ImportColumn(
      'interest',
      'Interested in',
      kind: ImportKind.choice,
      aliases: ['interest'],
      allowed: ['none', 'loan', 'gst', 'msme', 'itr'],
      values: {
        'not_decided': 'none',
        'gst_service': 'gst',
        'msme_service': 'msme',
        'income_tax_filing': 'itr',
        'income_tax': 'itr',
      },
    ),
    _notes,
  ],
);

/// Eswari Capital loans template: Applicant Name, Phone, Email, Address,
/// Loan Type, Loan Amount, Tenure (Months), Interest Rate, Bank Name, Notes.
const capitalLoanImport = ImportSpec(
  noun: 'loans',
  path: '/capital/loans/bulk_import/',
  listKey: 'loans',
  columns: [
    ImportColumn('applicant_name', 'Applicant name', required: true, aliases: ['applicant', 'name']),
    _phone,
    _email,
    ImportColumn('address', 'Address'),
    ImportColumn(
      'loan_type',
      'Loan type',
      kind: ImportKind.choice,
      aliases: ['type'],
      allowed: ['personal', 'business', 'home', 'vehicle', 'education', 'gold', 'mortgage'],
      values: {
        'personal_loan': 'personal',
        'business_loan': 'business',
        'home_loan': 'home',
        'vehicle_loan': 'vehicle',
        'education_loan': 'education',
        'gold_loan': 'gold',
        'mortgage_loan': 'mortgage',
      },
    ),
    ImportColumn('loan_amount', 'Loan amount', kind: ImportKind.number, aliases: ['amount']),
    ImportColumn('tenure_months', 'Tenure', kind: ImportKind.integer),
    ImportColumn('interest_rate', 'Interest rate', kind: ImportKind.number, aliases: ['rate']),
    ImportColumn('bank_name', 'Bank name', aliases: ['bank']),
    ImportColumn(
      'status',
      'Status',
      kind: ImportKind.choice,
      allowed: [
        'inquiry',
        'documents_pending',
        'under_review',
        'approved',
        'disbursed',
        'rejected',
        'closed',
      ],
    ),
    _notes,
  ],
);

/// Eswari Capital services template: Client Name, Phone, Email, Business,
/// City/State, Service Type, PAN Number, Aadhaar Number, Financial Year,
/// Service Fee, Notes.
const capitalServiceImport = ImportSpec(
  noun: 'services',
  path: '/capital/services/bulk_import/',
  listKey: 'services',
  columns: [
    ImportColumn('client_name', 'Client name', required: true, aliases: ['client', 'name']),
    _phone,
    _email,
    ImportColumn('business_name', 'Business', aliases: ['company']),
    ImportColumn('city_state', 'City/State', aliases: ['city', 'state', 'location']),
    ImportColumn(
      'service_type',
      'Service type',
      kind: ImportKind.choice,
      required: true,
      aliases: ['service'],
      allowed: [
        'gst_registration',
        'gst_filing',
        'gst_filing_monthly',
        'gst_filing_quarterly',
        'gst_amendment',
        'gst_cancellation',
        'lut_filing',
        'eway_bill',
        'gst_consultation',
        'msme_registration',
        'msme_certificate',
        'msme_amendment',
        'itr_filing',
        'income_tax_filing',
        'itr_notice',
        'tds_filing',
        'company_registration',
        'trademark',
        'accounting',
        'other',
      ],
      values: {
        'gst_registration_new': 'gst_registration',
        'gst_return_filing_monthly': 'gst_filing_monthly',
        'gst_return_filing_quarterly': 'gst_filing_quarterly',
        'gst_amendment_update': 'gst_amendment',
        'lut_filing_exports': 'lut_filing',
        'e_way_bill': 'eway_bill',
        'e_way_bill_generation': 'eway_bill',
        'gst_consultation_advisory': 'gst_consultation',
        'msme_udyam_registration': 'msme_registration',
        'udyam_registration': 'msme_registration',
      },
    ),
    ImportColumn('pan_number', 'PAN number', aliases: ['pan']),
    ImportColumn(
      'aadhaar_number',
      'Aadhaar number',
      kind: ImportKind.phone,
      aliases: ['aadhaar', 'aadhar', 'aadhar_number'],
    ),
    ImportColumn(
      'financial_year',
      'Financial year',
      required: true,
      aliases: ['financial', 'fy'],
    ),
    ImportColumn('service_fee', 'Service fee', kind: ImportKind.number, aliases: ['fee']),
    ImportColumn(
      'status',
      'Status',
      kind: ImportKind.choice,
      allowed: [
        'inquiry',
        'documentation',
        'processing',
        'completed',
        'on_hold',
        'cancelled',
        'documents_pending',
        'in_progress',
        'rejected',
      ],
    ),
    _notes,
  ],
);

/// Eswari Capital tasks template: Title, Description, Status, Priority, Due Date.
const capitalTaskImport = ImportSpec(
  noun: 'tasks',
  path: '/capital/tasks/bulk_import/',
  listKey: 'tasks',
  columns: [
    ImportColumn('title', 'Title', required: true, aliases: ['task', 'name']),
    ImportColumn('description', 'Description', aliases: ['notes']),
    ImportColumn(
      'status',
      'Status',
      kind: ImportKind.choice,
      allowed: [
        'in_progress',
        'follow_up',
        'document_collection',
        'processing',
        'completed',
        'rejected',
      ],
    ),
    ImportColumn('priority', 'Priority', kind: ImportKind.choice, allowed: _priorities),
    ImportColumn('due_date', 'Due date', kind: ImportKind.dateTime, aliases: ['due']),
  ],
);

