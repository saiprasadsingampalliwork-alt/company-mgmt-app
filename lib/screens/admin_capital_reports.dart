import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_card.dart';
import '../widgets/connects_fields.dart';

/// Eswari Capital reports.
///
/// The customer total and the capital task total are the full books. A
/// team member or a date range does not change them. The completed count
/// and the ranking use the shared task list (the same list the website
/// report ranks), filtered by assignee and by created date. Approved leave
/// follows the same filters and, with no member selected, counts every
/// approved leave, not only the capital team. Month and year change only
/// the monthly leave list. The staff overview from the group report is not
/// part of this page.
class AdminCapitalReports extends StatefulWidget {
  const AdminCapitalReports({
    super.key,
    required this.people,
    required this.customers,
    required this.tasks,
    required this.scoredTasks,
    required this.leaves,
  });

  final List<AdminPerson> people;
  final int customers;
  final List<CapitalTask> tasks;
  final List<GroupTask> scoredTasks;
  final List<AdminLeave> leaves;

  @override
  State<AdminCapitalReports> createState() => _AdminCapitalReportsState();
}

class _AdminCapitalReportsState extends State<AdminCapitalReports> {
  late int _month;
  late int _year;
  int? _memberId;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _month = today.month;
    _year = today.year;
  }

  bool get _ranged => _from != null && _to != null;

  List<AdminPerson> get _staff => widget.people.where((person) {
    final role = person.role.toLowerCase();
    return role == 'manager' || role == 'employee';
  }).toList();

  AdminPerson? get _member {
    final id = _memberId;
    if (id == null) return null;
    final match = _staff.where((person) => person.recordId == id);
    return match.isEmpty ? null : match.first;
  }

  List<AdminPerson> get _team {
    final member = _member;
    return member == null ? _staff : [member];
  }

  bool _inside(DateTime? value) {
    if (!_ranged) return true;
    if (value == null) return false;
    final day = dateOnly(value);
    return !day.isBefore(dateOnly(_from!)) && !day.isAfter(dateOnly(_to!));
  }

  List<GroupTask> get _scored {
    final id = _member?.recordId;
    return [
      for (final task in widget.scoredTasks)
        if ((id == null || task.assigneeId == id) && _inside(task.createdAt))
          task,
    ];
  }

  int get _approved {
    final id = _member?.recordId;
    return widget.leaves.where((leave) {
      if (leave.status.toLowerCase() != 'approved') return false;
      if (id != null && leave.userId != id) return false;
      return _inside(leave.start);
    }).length;
  }

  int get _managers =>
      _staff.where((person) => person.role.toLowerCase() == 'manager').length;

  int get _employees =>
      _staff.where((person) => person.role.toLowerCase() == 'employee').length;

  List<_Rank> get _ranks {
    final tasks = _scored;
    final rows = [
      for (var i = 0; i < _team.length; i++)
        _Rank(
          order: i,
          name: _team[i].name,
          completed: tasks
              .where(
                (task) =>
                    task.assigneeId == _team[i].recordId &&
                    task.status == 'completed',
              )
              .length,
        ),
    ];
    rows.sort((a, b) {
      final score = b.completed.compareTo(a.completed);
      return score != 0 ? score : a.order.compareTo(b.order);
    });
    return rows;
  }

  List<({String name, String role, int days})> get _monthLeaves {
    final start = DateTime(_year, _month);
    final end = DateTime(_year, _month + 1, 0);
    final rows = <({String name, String role, int days})>[];
    for (final person in _team) {
      var days = 0;
      for (final leave in widget.leaves) {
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
    final completed = _scored
        .where((task) => task.status == 'completed')
        .length;
    final ranks = _ranks;
    final shownRanks = ranks.take(10).toList();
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
                label: 'Capital Customers',
                value: '${widget.customers}',
                note: 'Total customers',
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
                label: 'Capital Tasks',
                value: '${widget.tasks.length}',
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
  const _Rank({
    required this.order,
    required this.name,
    required this.completed,
  });

  final int order;
  final String name;
  final int completed;

  int get score => completed * 5;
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
