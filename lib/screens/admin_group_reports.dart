import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// Eswari Group reports. Team, leads, tasks, and leave are already on the device.
/// A team member and a date range narrow leads, tasks, and the leave total.
/// Month and year only change the leave month.
class AdminGroupReports extends StatefulWidget {
  const AdminGroupReports({
    super.key,
    required this.people,
    required this.leads,
    required this.tasks,
    required this.leaves,
  });

  final List<AdminPerson> people;
  final List<GroupLead> leads;
  final List<GroupTask> tasks;
  final List<AdminLeave> leaves;

  @override
  State<AdminGroupReports> createState() => _AdminGroupReportsState();
}

class _AdminGroupReportsState extends State<AdminGroupReports> {
  int? _memberId;
  late int _month = DateTime.now().month;
  late int _year = DateTime.now().year;
  DateTime? _from;
  DateTime? _to;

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

  bool get _ranged => _from != null && _to != null;

  bool _inside(DateTime? value) {
    if (!_ranged) return true;
    if (value == null) return false;
    final day = dateOnly(value);
    return !day.isBefore(dateOnly(_from!)) && !day.isAfter(dateOnly(_to!));
  }

  List<GroupLead> get _leads {
    final id = _memberId;
    return widget.leads.where((lead) {
      if (id != null && lead.createdById != id) return false;
      return _inside(lead.createdAt);
    }).toList();
  }

  List<GroupTask> get _tasks {
    final id = _memberId;
    return widget.tasks.where((task) {
      if (id != null && task.assigneeId != id) return false;
      return _inside(task.createdAt);
    }).toList();
  }

  List<AdminLeave> get _leaves {
    final id = _memberId;
    return widget.leaves.where((leave) {
      if (id != null && leave.userId != id) return false;
      return _inside(leave.start);
    }).toList();
  }

  int get _approved => widget.leaves
      .where((leave) => leave.status.toLowerCase() == 'approved')
      .where((leave) {
        if (_memberId != null && leave.userId != _memberId) return false;
        return _inside(leave.start);
      })
      .length;

  int get _managers =>
      _staff.where((person) => person.role.toLowerCase() == 'manager').length;

  int get _employees =>
      _staff.where((person) => person.role.toLowerCase() == 'employee').length;

  List<_Rank> get _ranks {
    final tasks = _tasks;
    final rows = [
      for (final person in _team)
        _Rank(
          name: person.name,
          completed: tasks
              .where(
                (task) =>
                    task.assigneeId == person.recordId &&
                    task.status == 'completed',
              )
              .length,
        ),
    ];
    rows.sort((a, b) => b.completed.compareTo(a.completed));
    return rows;
  }

  List<_Work> get _work {
    final leads = _leads;
    final tasks = _tasks;
    return [
      for (final person in _team)
        _Work(
          name: person.name,
          leads: leads
              .where((lead) => lead.createdById == person.recordId)
              .length,
          tasks: tasks
              .where((task) => task.assigneeId == person.recordId)
              .length,
          completed: tasks
              .where(
                (task) =>
                    task.assigneeId == person.recordId &&
                    task.status == 'completed',
              )
              .length,
        ),
    ];
  }

  List<({String name, String role, int days})> get _monthLeaves {
    final start = DateTime(_year, _month);
    final end = DateTime(_year, _month + 1, 0);
    final rows = <({String name, String role, int days})>[];
    for (final person in _team) {
      var days = 0;
      for (final leave in _leaves) {
        if (leave.status.toLowerCase() != 'approved') continue;
        if (leave.userId == null || leave.userId != person.recordId) continue;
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final member = _member;
    final leads = _leads;
    final tasks = _tasks;
    final completed = tasks.where((task) => task.status == 'completed').length;
    final ranks = _ranks;
    final shownRanks = ranks.take(10).toList();
    final work = _work;
    final away = _monthLeaves;
    final present = _team.length - away.length;
    final totalDays = away.fold<int>(0, (sum, row) => sum + row.days);
    final shownAway = away.take(5).toList();
    final period = _ranged ? 'In selected period' : 'All time';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filters',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
                    return;
                  }
                  final match = _staff.where((person) => person.name == name);
                  setState(() {
                    _memberId = match.isEmpty ? null : match.first.recordId;
                  });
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
                onChanged: (from, to) => setState(() {
                  _from = from;
                  _to = to;
                }),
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
                label: member == null ? 'Team Members' : 'Selected Member',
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
                label: 'Total Leads',
                value: '${leads.length}',
                note: period,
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
                color: colors.accent,
                label: 'Total Tasks',
                value: '${tasks.length}',
                note: '$completed completed',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Metric(
                color: colors.warning,
                label: 'Approved Leaves',
                value: '$_approved',
                note: period,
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
                'Employee Performance Ranking',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Ranked by completed tasks (5 points each)',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 10),
              if (ranks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Text(
                      'No employee data available',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                )
              else ...[
                for (var i = 0; i < shownRanks.length; i++) ...[
                  _RankRow(rank: i + 1, row: shownRanks[i]),
                  if (i != shownRanks.length - 1) const SizedBox(height: 8),
                ],
                if (ranks.length > shownRanks.length) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      '+ ${ranks.length - shownRanks.length} more employees',
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Staff Performance Overview',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Leads created, tasks assigned, and completed tasks',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 10),
              if (work.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Text(
                      'No team members found for the selected filters',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                )
              else ...[
                const _Legend(),
                const SizedBox(height: 8),
                for (final row in work) ...[
                  _WorkRow(row: row),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    _Total(
                      value: '${leads.length}',
                      label: 'Total Leads',
                      color: colors.primary,
                    ),
                    _Total(
                      value: '${tasks.length}',
                      label: 'Total Tasks',
                      color: colors.accent,
                    ),
                    _Total(
                      value: '$completed',
                      label: 'Completed Tasks',
                      color: colors.success,
                    ),
                  ],
                ),
              ],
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
                for (final row in shownAway) ...[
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
                if (away.length > shownAway.length)
                  Center(
                    child: Text(
                      '+ ${away.length - shownAway.length} more members on leave',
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

class _Rank {
  const _Rank({required this.name, required this.completed});

  final String name;
  final int completed;

  int get score => completed * 5;
}

class _Work {
  const _Work({
    required this.name,
    required this.leads,
    required this.tasks,
    required this.completed,
  });

  final String name;
  final int leads;
  final int tasks;
  final int completed;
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
            maxLines: 2,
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

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.row});

  final int rank;
  final _Rank row;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = switch (rank) {
      1 => colors.caution,
      2 => colors.textSecondary,
      3 => colors.warning,
      _ => colors.textMuted,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: rank <= 3 ? tone.withValues(alpha: 0.08) : colors.raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank <= 3 ? tone.withValues(alpha: 0.45) : colors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tone,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Completed Tasks: ${row.completed}',
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
              ),
            ),
            Text(
              '${row.score}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: tone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        _Swatch('Leads', colors.primary),
        const SizedBox(width: 10),
        _Swatch('Tasks', colors.accent),
        const SizedBox(width: 10),
        _Swatch('Completed', colors.success),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: context.colors.textSecondary),
        ),
      ],
    );
  }
}

class _WorkRow extends StatelessWidget {
  const _WorkRow({required this.row});

  final _Work row;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                row.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _Figure(row.leads, colors.primary),
            const SizedBox(width: 8),
            _Figure(row.tasks, colors.accent),
            const SizedBox(width: 8),
            _Figure(row.completed, colors.success),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.color);

  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      child: Text(
        '$value',
        textAlign: TextAlign.end,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.value, required this.label, required this.color});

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
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: context.colors.textMuted),
          ),
        ],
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
    final chosen = from != null && to != null;
    final label = !chosen
        ? 'Select date range'
        : _same(from!, to!)
        ? _named(from!)
        : '${_named(from!)} – ${_named(to!)}';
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

String _countWord(int count, String one, String many) {
  return '$count ${count == 1 ? one : many}';
}

bool _same(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _named(DateTime value) {
  final local = value.toLocal();
  return '${monthShort[local.month - 1]} ${local.day}, ${local.year}';
}
