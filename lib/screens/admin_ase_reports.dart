import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

typedef AseReportCount = Future<int> Function({
  int? personId,
  DateTime? from,
  DateTime? to,
});

/// ASE Technologies reports. Month and year change the leave month.
/// A team member or a date range also narrows the lead and customer totals.
class AdminAseReports extends StatefulWidget {
  const AdminAseReports({
    super.key,
    required this.people,
    required this.leaves,
    required this.leads,
    required this.customers,
    this.loadLeads,
    this.loadCustomers,
  });

  final List<AdminPerson> people;
  final List<AdminLeave> leaves;
  final int leads;
  final int customers;
  final AseReportCount? loadLeads;
  final AseReportCount? loadCustomers;

  @override
  State<AdminAseReports> createState() => _AdminAseReportsState();
}

class _AdminAseReportsState extends State<AdminAseReports> {
  int? _memberId;
  late int _month = DateTime.now().month;
  late int _year = DateTime.now().year;
  DateTime? _from;
  DateTime? _to;
  late int _leads = widget.leads;
  late int _customers = widget.customers;

  List<AdminPerson> get _staff {
    return widget.people.where((person) {
      final role = person.role.toLowerCase();
      return role == 'manager' || role == 'employee';
    }).toList();
  }

  List<AdminPerson> get _team {
    final id = _memberId;
    if (id == null) return _staff;
    return _staff.where((person) => person.recordId == id).toList();
  }

  AdminPerson? get _member {
    final id = _memberId;
    if (id == null) return null;
    for (final person in _staff) {
      if (person.recordId == id) return person;
    }
    return null;
  }

  int get _managers =>
      _staff.where((person) => person.role.toLowerCase() == 'manager').length;

  int get _employees =>
      _staff.where((person) => person.role.toLowerCase() == 'employee').length;

  List<AdminLeave> get _approved {
    return widget.leaves.where((leave) {
      if (leave.status.toLowerCase() != 'approved') return false;
      final member = _memberId;
      if (member != null && !_samePerson(leave, member)) return false;
      final start = leave.start;
      if (_from != null || _to != null) {
        if (start == null) return false;
        final day = dateOnly(start);
        if (_from != null && day.isBefore(dateOnly(_from!))) return false;
        if (_to != null && day.isAfter(dateOnly(_to!))) return false;
      }
      return true;
    }).toList();
  }

  bool _samePerson(AdminLeave leave, int id) {
    if (leave.userId != null) return leave.userId == id;
    for (final person in widget.people) {
      if (person.recordId != id) continue;
      return leave.name.trim().toLowerCase() ==
          person.name.trim().toLowerCase();
    }
    return false;
  }

  List<({String name, String role, int days})> get _monthLeaves {
    final start = DateTime(_year, _month);
    final end = DateTime(_year, _month + 1, 0);
    final rows = <({String name, String role, int days})>[];
    for (final person in _team) {
      var days = 0;
      for (final leave in widget.leaves) {
        if (leave.status.toLowerCase() != 'approved') continue;
        final id = person.recordId;
        if (id == null || !_samePerson(leave, id)) continue;
        final began = leave.start;
        if (began == null) continue;
        final day = dateOnly(began);
        if (day.isBefore(start) || day.isAfter(end)) continue;
        days += inclusiveDays(began, leave.end ?? began);
      }
      if (days > 0) {
        rows.add((name: person.name, role: person.role, days: days));
      }
    }
    return rows;
  }

  Future<void> _refreshCounts() async {
    final leads = widget.loadLeads;
    final customers = widget.loadCustomers;
    if (_memberId == null && _from == null && _to == null) {
      if (!mounted) return;
      setState(() {
        _leads = widget.leads;
        _customers = widget.customers;
      });
      return;
    }
    if (leads == null || customers == null) return;
    try {
      final totals = await Future.wait([
        leads(personId: _memberId, from: _from, to: _to),
        customers(personId: _memberId, from: _from, to: _to),
      ]);
      if (!mounted) return;
      setState(() {
        _leads = totals[0];
        _customers = totals[1];
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final member = _member;
    final away = _monthLeaves;
    final present = _team.length - away.length;
    final totalDays = away.fold<int>(0, (sum, row) => sum + row.days);
    final shown = away.take(5).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filters',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ConnectsSelectField(
                label: 'Team member',
                value: member?.name ?? '',
                placeholder: 'All team members',
                options: [
                  'All team members',
                  for (final person in _staff) person.name,
                ],
                onChanged: (name) {
                  if (name == 'All team members') {
                    setState(() => _memberId = null);
                  } else {
                    final match = _staff.where((person) => person.name == name);
                    setState(() {
                      _memberId = match.isEmpty ? null : match.first.recordId;
                    });
                  }
                  _refreshCounts();
                },
              ),
              const SizedBox(height: 10),
              ConnectsSelectField(
                label: 'Month',
                value: monthNames[_month - 1],
                options: monthNames,
                onChanged: (name) {
                  final index = monthNames.indexOf(name);
                  if (index < 0) return;
                  setState(() => _month = index + 1);
                },
              ),
              const SizedBox(height: 10),
              ConnectsSelectField(
                label: 'Year',
                value: '$_year',
                options: [
                  for (final year in [_year - 1, _year, _year + 1]) '$year',
                ],
                onChanged: (value) {
                  final year = int.tryParse(value);
                  if (year == null) return;
                  setState(() => _year = year);
                },
              ),
              const SizedBox(height: 10),
              _DateRange(
                from: _from,
                to: _to,
                onChanged: (from, to) {
                  setState(() {
                    _from = from;
                    _to = to;
                  });
                  _refreshCounts();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Metric(
                color: colors.primary,
                label: member == null ? 'Team' : 'Member',
                value: '${_team.length}',
                note: member == null
                    ? '${_countWord(_managers, 'manager', 'managers')}, '
                          '${_countWord(_employees, 'employee', 'employees')}'
                    : member.role,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Metric(
                color: colors.success,
                label: 'Leads',
                value: '$_leads',
                note: 'Total ASE leads',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Metric(
                color: const Color(0xFF7C3AED),
                label: 'Customers',
                value: '$_customers',
                note: 'Total ASE customers',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Metric(
                color: colors.warning,
                label: 'Leaves',
                value: '${_approved.length}',
                note: _from == null && _to == null
                    ? 'All time'
                    : 'In selected period',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ASE Team Summary',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _SummaryTile(
                      value: '$_leads',
                      label: 'Total ASE Leads',
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryTile(
                      value: '$_customers',
                      label: 'Total ASE Customers',
                      color: colors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly Leaves – ${monthShort[_month - 1]} $_year',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (away.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Text(
                      'Perfect attendance this month!',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                )
              else ...[
                Row(
                  children: [
                    _LeaveCount(
                      value: '$totalDays',
                      label: 'Total Days',
                      color: colors.primary,
                    ),
                    _LeaveCount(
                      value: '${away.length}',
                      label: 'On Leave',
                      color: colors.warning,
                    ),
                    _LeaveCount(
                      value: '$present',
                      label: 'Present',
                      color: colors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Leave Details',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (final row in shown) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.raised,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  row.role,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: colors.border),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              child: Text(
                                _countWord(row.days, 'day', 'days'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (away.length > shown.length)
                  Center(
                    child: Text(
                      '+ ${away.length - shown.length} more members on leave',
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String _countWord(int count, String one, String many) {
  return '$count ${count == 1 ? one : many}';
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.color,
    required this.label,
    required this.value,
    required this.note,
  });

  final Color color;
  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.soften(color),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveCount extends StatelessWidget {
  const _LeaveCount({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: context.colors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _DateRange extends StatelessWidget {
  const _DateRange({
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime? from, DateTime? to) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final chosen = from != null || to != null;
    final label = !chosen
        ? 'Select date range'
        : from != null && to != null && !_same(from!, to!)
        ? '${_named(from!)} – ${_named(to!)}'
        : _named(from ?? to!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date range',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Material(
          color: colors.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final now = DateTime.now();
              final start = from ?? now;
              final end = to ?? start;
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035, 12, 31),
                initialDateRange: DateTimeRange(
                  start: DateTime(start.year, start.month, start.day),
                  end: DateTime(end.year, end.month, end.day),
                ),
                currentDate: now,
                helpText: 'Select date range',
              );
              if (picked == null) return;
              onChanged(
                DateTime(
                  picked.start.year,
                  picked.start.month,
                  picked.start.day,
                ),
                DateTime(picked.end.year, picked.end.month, picked.end.day),
              );
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.date_range_outlined,
                      size: 18,
                      color: chosen ? colors.primary : colors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: chosen ? colors.textPrimary : colors.textMuted,
                        ),
                      ),
                    ),
                    if (chosen)
                      IconButton(
                        tooltip: 'Clear date',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onChanged(null, null),
                        icon: Icon(
                          Icons.close,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                      )
                    else
                      const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

bool _same(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _named(DateTime value) {
  final local = value.toLocal();
  return '${monthShort[local.month - 1]} ${local.day}, ${local.year}';
}
