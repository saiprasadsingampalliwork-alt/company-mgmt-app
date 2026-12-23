import 'package:flutter/material.dart';

import '../theme/connects_theme.dart';
import '../utils/format.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  DateTime _from = DateTime(2026, 10, 13);
  DateTime _to = DateTime(2026, 11, 12);

  static const _customersInWindow = 176;
  static const _windowDays = 31;
  static final _conversionDays = <DateTime>[
    DateTime(2026, 10, 18),
    DateTime(2026, 10, 27),
    DateTime(2026, 11, 4),
    DateTime(2026, 11, 11),
  ];

  static const _converters = <({String name, int count, int customers})>[
    (name: 'Shivani Sangaru', count: 40, customers: 1512),
    (name: 'SAILAJA', count: 30, customers: 1275),
    (name: 'Bhamidipati Venkata Krishna Avinash', count: 23, customers: 121),
    (name: 'Bondada Sravani', count: 4, customers: 189),
    (name: 'JAHNAVI', count: 2, customers: 1008),
  ];

  List<DateTime> get _days {
    final start = dateOnly(_from);
    final end = dateOnly(_to);
    final span = end.difference(start).inDays;
    return [
      for (var offset = 0; offset <= span; offset++)
        start.add(Duration(days: offset)),
    ];
  }

  int _countOn(DateTime day) =>
      _conversionDays.where((item) => isSameDay(item, day)).length;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final days = _days;
    final conversions = days.fold<int>(0, (sum, day) => sum + _countOn(day));
    final customers = days.isEmpty
        ? 0
        : (_customersInWindow * days.length / _windowDays).round().clamp(
            conversions,
            9999,
          );
    final pending = customers - conversions;
    final rate = customers == 0 ? 0.0 : conversions * 100 / customers;

    return ConnectsPage(
      children: [
        Text(
          'Track customer-to-lead conversion metrics and trends',
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
        _RangeButton(
          label: '${formatFullDate(_from)} – ${formatFullDate(_to)}',
          onTap: _pickRange,
        ),
        _MetricCard(
          label: 'Conversion Rate',
          value: '${rate.toStringAsFixed(1)}%',
          subtitle: '$conversions of $customers customers converted',
          icon: Icons.trending_up,
          color: colors.primary,
        ),
        _MetricCard(
          label: 'Pending Conversions',
          value: '$pending',
          subtitle: 'Customers awaiting conversion',
          icon: Icons.schedule,
          color: colors.warning,
        ),
        _MetricCard(
          label: 'Total Conversions',
          value: '$conversions',
          subtitle: 'Customers converted to leads',
          icon: Icons.leaderboard_outlined,
          color: colors.success,
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Conversion Trend',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                'Daily conversion counts over time',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 16),
              _TrendChart(
                points: [
                  for (final day in days) (day: day, count: _countOn(day)),
                ],
              ),
            ],
          ),
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Top Converters',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                'Users with highest conversion counts',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 8),
              for (final person in _converters) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              person.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${person.count} conversions (${_share(person.count, person.customers)} rate) of ${person.customers}',
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${person.count}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (person != _converters.last)
                  Divider(height: 1, color: colors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _share(int count, int customers) {
    if (customers == 0) return '0%';
    return '${(count * 100 / customers).toStringAsFixed(1)}%';
  }

  Future<void> _pickRange() async {
    final result = await showConnectsSheet<({DateTime from, DateTime to})>(
      context,
      _RangeSheet(from: _from, to: _to),
    );
    if (result == null) return;
    setState(() {
      _from = dateOnly(result.from);
      _to = dateOnly(result.to);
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
    return Material(
      color: colors.surface,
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
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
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

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.points});

  final List<({DateTime day, int count})> points;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (points.isEmpty) {
      return Text(
        'Choose a valid date range.',
        style: TextStyle(color: colors.textSecondary),
      );
    }
    final maxCount = points.fold<int>(
      1,
      (max, point) => point.count > max ? point.count : max,
    );
    final hasAny = points.any((point) => point.count > 0);
    if (!hasAny) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SizedBox(
          height: 140,
          child: Center(
            child: Text(
              'No conversions in this range',
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final point in points)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: point.count == 0
                              ? colors.border
                              : colors.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                        child: SizedBox(
                          height: point.count == 0
                              ? 4
                              : 16 + (point.count / maxCount) * 96,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              formatDayMonth(points.first.day),
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
            Text(
              formatDayMonth(points.last.day),
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _RangeSheet extends StatefulWidget {
  const _RangeSheet({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  @override
  State<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<_RangeSheet> {
  late DateTime _from = widget.from;
  late DateTime _to = widget.to;

  bool get _valid => !dateOnly(_to).isBefore(dateOnly(_from));

  @override
  Widget build(BuildContext context) {
    return ConnectsSheetFrame(
      title: 'Date range',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Cancel',
              primary: false,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Apply',
              onPressed: _valid
                  ? () => Navigator.pop(context, (from: _from, to: _to))
                  : null,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsDateField(
            label: 'From',
            value: _from,
            onChanged: (value) {
              if (value != null) setState(() => _from = value);
            },
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'To',
            value: _to,
            error: _valid ? null : 'End date should be on or after the start.',
            onChanged: (value) {
              if (value != null) setState(() => _to = value);
            },
          ),
        ],
      ),
    );
  }
}
