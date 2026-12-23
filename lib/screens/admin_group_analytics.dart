import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// Eswari Group customer-to-lead conversion. Read-only.
class AdminGroupAnalytics extends StatefulWidget {
  const AdminGroupAnalytics({super.key, this.load});

  final Future<GroupConversion> Function(DateTime from, DateTime to)? load;

  @override
  State<AdminGroupAnalytics> createState() => _AdminGroupAnalyticsState();
}

class _AdminGroupAnalyticsState extends State<AdminGroupAnalytics> {
  late DateTime _from;
  late DateTime _to;
  GroupConversion? _report;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final today = dateOnly(DateTime.now());
    _from = today.subtract(const Duration(days: 30));
    _to = today;
    _load();
  }

  Future<void> _load() async {
    final load = widget.load;
    if (load == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => _loading = _report == null);
    try {
      final report = await load(_from, _to);
      if (!mounted) return;
      setState(() {
        _report = report;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = shownError(error, 'Could not load conversion analytics.');
        _loading = false;
      });
    }
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      initialDateRange: DateTimeRange(start: _from, end: _to),
      currentDate: DateTime.now(),
      helpText: 'Select date range',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _from = dateOnly(picked.start);
      _to = dateOnly(picked.end);
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final report = _report;
    return ConnectsPage(
      children: [
        Text(
          'Track customer-to-lead conversion metrics and trends',
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
        _RangeButton(
          label: '${_written(_from)} – ${_written(_to)}',
          onTap: _pickRange,
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (report == null)
          Text(
            _error ?? 'Could not load conversion analytics.',
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          )
        else ...[
          ConnectsCard(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Figure(
                    label: 'Rate',
                    value: '${report.rate.toStringAsFixed(1)}%',
                    note: '${report.convertedCustomers} of ${report.totalCustomers}',
                    color: colors.primary,
                  ),
                  VerticalDivider(width: 1, color: colors.border),
                  _Figure(
                    label: 'Pending',
                    value: '${report.pending}',
                    note: 'Awaiting',
                    color: colors.warning,
                  ),
                  VerticalDivider(width: 1, color: colors.border),
                  _Figure(
                    label: 'Converted',
                    value: '${report.convertedCustomers}',
                    note: 'Into leads',
                    color: colors.success,
                  ),
                ],
              ),
            ),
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
                _TrendChart(points: report.trend),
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
                const SizedBox(height: 12),
                if (report.converters.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'No conversion data available',
                        style: TextStyle(fontSize: 13, color: colors.textMuted),
                      ),
                    ),
                  )
                else
                  for (
                    var index = 0;
                    index < report.converters.length;
                    index++
                  ) ...[
                    if (index > 0) const SizedBox(height: 8),
                    _ConverterRow(person: report.converters[index]),
                  ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

String _written(DateTime day) =>
    '${monthShort[day.month - 1]} ${day.day}, ${day.year}';

String _dayLabel(DateTime day) => '${monthShort[day.month - 1]} ${day.day}';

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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.note,
    required this.color,
  });

  final String label;
  final String value;
  final String note;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                height: 1.1,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConverterRow extends StatelessWidget {
  const _ConverterRow({required this.person});

  final GroupConverter person;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${person.converted} conversions (${person.rate.toStringAsFixed(1)}% rate)',
                    style: TextStyle(fontSize: 12, color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${person.converted}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    height: 1.1,
                  ),
                ),
                Text(
                  'of ${person.customers}',
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.points});

  final List<GroupConversionPoint> points;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasAny = points.any((point) => point.count > 0);
    if (!hasAny) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No conversions in this period',
            style: TextStyle(fontSize: 13, color: colors.textMuted),
          ),
        ),
      );
    }
    final first = points.first.day;
    final last = points.last.day;
    return Column(
      children: [
        SizedBox(
          height: 160,
          width: double.infinity,
          child: CustomPaint(
            painter: _TrendPainter(
              counts: [for (final point in points) point.count],
              line: colors.primary,
              grid: colors.border,
              surface: colors.surface,
            ),
          ),
        ),
        if (first != null && last != null) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _dayLabel(first),
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
              Text(
                _dayLabel(last),
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.counts,
    required this.line,
    required this.grid,
    required this.surface,
  });

  final List<int> counts;
  final Color line;
  final Color grid;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTWH(4, 8, size.width - 8, size.height - 16);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = plot.top + plot.height * row / 3;
      _dash(canvas, Offset(plot.left, y), Offset(plot.right, y), gridPaint);
    }
    if (counts.isEmpty) return;
    final maxCount = counts.fold<int>(
      1,
      (max, count) => count > max ? count : max,
    );
    final path = Path();
    final dots = <Offset>[];
    for (var index = 0; index < counts.length; index++) {
      final x = counts.length == 1
          ? plot.center.dx
          : plot.left + plot.width * index / (counts.length - 1);
      final y = plot.bottom - plot.height * (counts[index] / maxCount);
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      if (counts[index] > 0) dots.add(Offset(x, y));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    final fill = Paint()..color = line;
    final hole = Paint()..color = surface;
    for (final dot in dots) {
      canvas.drawCircle(dot, 4, fill);
      canvas.drawCircle(dot, 1.8, hole);
    }
  }

  void _dash(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dash = 3.0;
    const gap = 3.0;
    final delta = end - start;
    final total = delta.distance;
    if (total == 0) return;
    final step = delta / total;
    var drawn = 0.0;
    while (drawn < total) {
      final next = (drawn + dash).clamp(0, total).toDouble();
      canvas.drawLine(start + step * drawn, start + step * next, paint);
      drawn = next + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.counts != counts ||
        oldDelegate.line != line ||
        oldDelegate.grid != grid;
  }
}
