import 'package:flutter/material.dart';

import '../theme/connects_theme.dart';
import '../utils/format.dart';

class _Staff {
  const _Staff({
    required this.name,
    required this.short,
    required this.manager,
    required this.leads,
    required this.tasks,
    this.completed = 0,
    this.leaveDays = const [],
  });

  final String name;
  final String short;
  final bool manager;
  final int leads;
  final int tasks;
  final int completed;
  final List<DateTime> leaveDays;
}

final _team = <_Staff>[
  _Staff(
    name: 'Shivani Sangaru',
    short: 'Shivani',
    manager: true,
    leads: 18,
    tasks: 4,
    completed: 1,
    leaveDays: [DateTime(2026, 10, 8)],
  ),
  _Staff(
    name: 'SAILAJA',
    short: 'Sailaja',
    manager: true,
    leads: 12,
    tasks: 3,
    leaveDays: [DateTime(2026, 10, 9)],
  ),
  _Staff(
    name: 'Bhamidipati Venkata Krishna Avinash',
    short: 'Avinash',
    manager: false,
    leads: 8,
    tasks: 2,
    completed: 0,
    leaveDays: [DateTime(2026, 10, 15)],
  ),
  _Staff(
    name: 'Bondada Sravani',
    short: 'Sravani',
    manager: false,
    leads: 4,
    tasks: 2,
    leaveDays: [DateTime(2026, 10, 20)],
  ),
  const _Staff(
    name: 'JAHNAVI',
    short: 'Jahnavi',
    manager: false,
    leads: 3,
    tasks: 1,
  ),
  const _Staff(
    name: 'Sai Prasad Singampalli',
    short: 'Sai',
    manager: false,
    leads: 2,
    tasks: 1,
  ),
  const _Staff(
    name: 'Nandini Gottipati',
    short: 'Nandini',
    manager: false,
    leads: 1,
    tasks: 1,
  ),
  const _Staff(
    name: 'Karthik Reddy',
    short: 'Karthik',
    manager: false,
    leads: 1,
    tasks: 1,
  ),
  const _Staff(
    name: 'Meena Rao',
    short: 'Meena',
    manager: false,
    leads: 1,
    tasks: 0,
  ),
  const _Staff(
    name: 'Arjun Das',
    short: 'Arjun',
    manager: false,
    leads: 0,
    tasks: 0,
  ),
];

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _member = 'All Team Members';
  DateTime? _from;
  DateTime? _to;

  List<_Staff> get _visible {
    if (_member == 'All Team Members') return _team;
    return _team.where((person) => person.name == _member).toList();
  }

  DateTime get _leaveMonth => _to ?? DateTime(2026, 11, 1);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final people = _visible;
    final managers = people.where((person) => person.manager).length;
    final employees = people.length - managers;
    final leads = people.fold<int>(0, (sum, person) => sum + person.leads);
    final tasks = people.fold<int>(0, (sum, person) => sum + person.tasks);
    final completed = people.fold<int>(
      0,
      (sum, person) => sum + person.completed,
    );
    final leaves = people.fold<int>(
      0,
      (sum, person) => sum + person.leaveDays.length,
    );
    final rangeLabel = _from == null || _to == null
        ? 'All time'
        : '${formatFullDate(_from!)} – ${formatFullDate(_to!)}';
    final monthLeaves = [
      for (final person in people)
        for (final day in person.leaveDays)
          if (day.year == _leaveMonth.year && day.month == _leaveMonth.month)
            (person: person, day: day),
    ];

    return ConnectsPage(
      children: [
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ConnectsIcon(
                    Icons.filter_alt_outlined,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Filters & Options',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConnectsSelectField(
                label: 'Team Member',
                value: _member,
                options: [
                  'All Team Members',
                  for (final person in _team) person.name,
                ],
                onChanged: (value) => setState(() => _member = value),
              ),
              const SizedBox(height: 12),
              Text(
                'Date Range',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              _RangeButton(
                label: _from == null || _to == null
                    ? 'Select date range'
                    : '${formatFullDate(_from!)} – ${formatFullDate(_to!)}',
                onTap: _pickRange,
              ),
            ],
          ),
        ),
        _MetricCard(
          label: 'Team Members',
          value: '${people.length}',
          subtitle: _rosterLabel(managers, employees),
          icon: Icons.groups_outlined,
          color: colors.primary,
        ),
        _MetricCard(
          label: 'Total Leads',
          value: '$leads',
          subtitle: rangeLabel,
          icon: Icons.person_outline,
          color: colors.success,
        ),
        _MetricCard(
          label: 'Total Tasks',
          value: '$tasks',
          subtitle: '$completed completed',
          icon: Icons.checklist_outlined,
          color: colors.accent,
        ),
        _MetricCard(
          label: 'Approved Leaves',
          value: '$leaves',
          subtitle: rangeLabel,
          icon: Icons.event_available_outlined,
          color: colors.warning,
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Staff Performance Overview',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                'Leads created, tasks assigned, and completion by team member',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 16),
              _PerformanceChart(people: people),
              const SizedBox(height: 12),
              const _Legend(),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Total(
                    label: 'Total leads',
                    value: '$leads',
                    color: colors.primary,
                  ),
                  _Total(
                    label: 'Total tasks',
                    value: '$tasks',
                    color: colors.warning,
                  ),
                  _Total(
                    label: 'Completed tasks',
                    value: '$completed',
                    color: colors.success,
                  ),
                ],
              ),
            ],
          ),
        ),
        for (final person in people) _PersonRow(person: person),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ConnectsIcon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Monthly Leaves – ${formatMonthYear(_leaveMonth)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (monthLeaves.isEmpty)
                Row(
                  children: [
                    ConnectsIcon(
                      Icons.check_circle_outline,
                      size: 18,
                      color: colors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Perfect attendance this month!',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                )
              else
                for (final leave in monthLeaves)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            leave.person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          formatFullDate(leave.day),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  String _rosterLabel(int managers, int employees) {
    final managerLabel = managers == 1 ? '1 manager' : '$managers managers';
    final employeeLabel = employees == 1
        ? '1 employee'
        : '$employees employees';
    return '$managerLabel, $employeeLabel';
  }

  Future<void> _pickRange() async {
    final result = await showConnectsSheet<({DateTime? from, DateTime? to})>(
      context,
      _RangeSheet(from: _from, to: _to),
    );
    if (result == null) return;
    setState(() {
      _from = result.from == null ? null : dateOnly(result.from!);
      _to = result.to == null ? null : dateOnly(result.to!);
    });
  }
}

class _RangeButton extends StatelessWidget {
  const _RangeButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final empty = label == 'Select date range';
    return Material(
      color: colors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                ConnectsIcon(
                  Icons.date_range_outlined,
                  size: 16,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: empty ? colors.textMuted : colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.6,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soften(color, 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SizedBox(
              width: 36,
              height: 36,
              child: ConnectsIcon(icon, size: 18, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformanceChart extends StatelessWidget {
  const _PerformanceChart({required this.people});

  final List<_Staff> people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxValue = people.fold<int>(1, (max, person) {
      final local = [
        person.leads,
        person.tasks,
        person.completed,
      ].reduce((a, b) => a > b ? a : b);
      return local > max ? local : max;
    });
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: people.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final person = people[index];
          return SizedBox(
            width: 52,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _Bar(
                        value: person.leads,
                        max: maxValue,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 2),
                      _Bar(
                        value: person.tasks,
                        max: maxValue,
                        color: colors.warning,
                      ),
                      const SizedBox(width: 2),
                      _Bar(
                        value: person.completed,
                        max: maxValue,
                        color: colors.success,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  person.short,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: colors.textSecondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.max, required this.color});

  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final height = value == 0 ? 3.0 : 8 + (value / max) * 120;
    return Expanded(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: value == 0 ? context.colors.border : color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
          child: SizedBox(height: height, width: double.infinity),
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
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        _LegendItem(color: colors.primary, label: 'Leads created'),
        _LegendItem(color: colors.warning, label: 'Tasks assigned'),
        _LegendItem(color: colors.success, label: 'Completed tasks'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
          child: const SizedBox(width: 10, height: 10),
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

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: context.colors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person});

  final _Staff person;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            person.manager ? 'Manager' : 'Employee',
            style: TextStyle(fontSize: 11, color: colors.textMuted),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Total(
                label: 'Leads',
                value: '${person.leads}',
                color: colors.primary,
              ),
              _Total(
                label: 'Tasks',
                value: '${person.tasks}',
                color: colors.warning,
              ),
              _Total(
                label: 'Completed',
                value: '${person.completed}',
                color: colors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RangeSheet extends StatefulWidget {
  const _RangeSheet({required this.from, required this.to});

  final DateTime? from;
  final DateTime? to;

  @override
  State<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<_RangeSheet> {
  late DateTime? _from = widget.from;
  late DateTime? _to = widget.to;

  bool get _valid =>
      _from == null ||
      _to == null ||
      !dateOnly(_to!).isBefore(dateOnly(_from!));

  @override
  Widget build(BuildContext context) {
    return ConnectsSheetFrame(
      title: 'Date range',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Clear',
              primary: false,
              onPressed: () => Navigator.pop(context, (from: null, to: null)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Apply',
              onPressed: !_valid || _from == null || _to == null
                  ? null
                  : () => Navigator.pop(context, (from: _from, to: _to)),
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsDateField(
            label: 'From',
            value: _from,
            placeholder: 'Select date',
            onChanged: (value) => setState(() => _from = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'To',
            value: _to,
            placeholder: 'Select date',
            error: _valid ? null : 'End date should be on or after the start.',
            onChanged: (value) => setState(() => _to = value),
          ),
        ],
      ),
    );
  }
}
