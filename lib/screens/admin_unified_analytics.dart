import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// Cross-company analytics. Read-only.
///
/// The website loads overview, funnel, scorecards, and the revenue trend
/// for the selected period, then lists saved report schedules. Creating a
/// schedule is a write, so this screen only shows the ones already saved.
class AdminUnifiedAnalytics extends StatefulWidget {
  const AdminUnifiedAnalytics({super.key, this.load, this.loadSchedules});

  final Future<UnifiedAnalytics> Function(String period)? load;
  final Future<List<InsightSchedule>> Function()? loadSchedules;

  @override
  State<AdminUnifiedAnalytics> createState() => _AdminUnifiedAnalyticsState();
}

class _AdminUnifiedAnalyticsState extends State<AdminUnifiedAnalytics> {
  static const _tabs = [
    'Overview',
    'Conversion Funnel',
    'Employee Scorecards',
    'Scheduled Reports',
  ];

  String _period = 'month';
  String _tab = _tabs.first;
  UnifiedAnalytics? _report;
  List<InsightSchedule> _schedules = const [];
  bool _loading = true;
  bool _schedulesReady = false;
  String? _error;
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _loadSchedules();
  }

  Future<void> _load() async {
    final load = widget.load;
    final ticket = ++_ticket;
    if (load == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await load(_period);
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _report = report;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _error = shownError(error, 'Could not load unified analytics.');
        _loading = false;
      });
    }
  }

  Future<void> _loadSchedules() async {
    final load = widget.loadSchedules;
    if (load == null) {
      if (mounted) setState(() => _schedulesReady = true);
      return;
    }
    try {
      final rows = await load();
      if (!mounted) return;
      setState(() {
        _schedules = rows;
        _schedulesReady = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _schedulesReady = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final report = _report;
    return ConnectsPage(
      children: [
        // const Text(
        //   'Cross-Company Analytics',
        //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        // ),
        // Text(
        //   'Unified view across Eswari Group, ASE Technologies & Eswari Capital',
        //   style: TextStyle(
        //     fontSize: 13,
        //     height: 1.35,
        //     color: colors.textSecondary,
        //   ),
        // ),
        ConnectsSelectField(
          label: 'Period',
          value: UnifiedAnalytics.labelFor(_period),
          options: [
            for (final period in UnifiedAnalytics.periods)
              UnifiedAnalytics.labelFor(period),
          ],
          onChanged: (label) {
            final next = UnifiedAnalytics.periodFor(label);
            if (next == _period) return;
            setState(() => _period = next);
            _load();
          },
        ),
        if (_error != null)
          ConnectsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _error!,
                  style: TextStyle(fontSize: 13, color: colors.danger),
                ),
                const SizedBox(height: 8),
                ConnectsButton(label: 'Retry', expand: false, onPressed: _load),
              ],
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading analytics...', style: TextStyle(fontSize: 13)),
                ],
              ),
            ),
          )
        else ...[
          _TabGrid(
            tabs: _tabs,
            selected: _tab,
            onSelected: (tab) => setState(() => _tab = tab),
          ),
          if (_tab == 'Overview')
            _Overview(report: report)
          else if (_tab == 'Conversion Funnel')
            _Funnel(funnel: report?.funnel)
          else if (_tab == 'Employee Scorecards')
            _Scorecards(people: report?.scorecards ?? const [])
          else
            _Schedules(ready: _schedulesReady, schedules: _schedules),
        ],
      ],
    );
  }
}

class _TabGrid extends StatelessWidget {
  const _TabGrid({
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<String> tabs;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return ConnectsGrid(
      gap: 8,
      children: [
        for (final tab in tabs)
          _TabButton(
            label: tab,
            selected: tab == selected,
            onTap: () => onSelected(tab),
          ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.soften(colors.primary) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? colors.primary : colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: selected ? colors.primaryText : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.report});

  final UnifiedAnalytics? report;

  @override
  Widget build(BuildContext context) {
    final overview = report?.overview;
    if (overview == null) {
      return const _Empty('No data available.');
    }
    final colors = context.colors;
    final ase = overview.ase;
    final capital = overview.capital;
    final group = overview.group;
    return Column(
      children: [
        ConnectsGrid(
          gap: 10,
          children: [
            _Kpi(
              label: 'ASE Revenue',
              value: formatInsightAmount(ase.revenue),
              subtitle: '${ase.dealsWon} deals won',
              icon: Icons.payments_outlined,
              color: colors.success,
            ),
            _Kpi(
              label: 'Capital Loans Disbursed',
              value: formatInsightAmount(capital.loanValue),
              subtitle: '${capital.loansDisbursed} loans',
              icon: Icons.account_balance_outlined,
              color: colors.primary,
            ),
            _Kpi(
              label: 'Pipeline Value',
              value: formatInsightAmount(ase.pipeline),
              subtitle: 'Proposals + Negotiating',
              icon: Icons.trending_up,
              color: colors.accent,
            ),
            _Kpi(
              label: 'Total Employees',
              value: '${overview.employees}',
              subtitle: '${overview.pendingLeaves} pending leaves',
              icon: Icons.groups_outlined,
              color: colors.warning,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Lines(
          title: 'Eswari Group (Real Estate)',
          icon: Icons.apartment_outlined,
          color: colors.primary,
          rows: [
            _Line('Total Leads', '${group.leadsTotal}'),
            _Line(
              'New This Period',
              '${group.leadsPeriod}',
              colors.primaryText,
            ),
            _Line('Hot Leads', '${group.leadsHot}', colors.danger),
            _Line('Total Customers', '${group.customersTotal}'),
            _Line(
              'New Customers',
              '${group.customersPeriod}',
              colors.primaryText,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Lines(
          title: 'ASE Technologies (Marketing)',
          icon: Icons.campaign_outlined,
          color: colors.success,
          rows: [
            _Line('Total Leads', '${ase.leadsTotal}'),
            _Line('New This Period', '${ase.leadsPeriod}', colors.primaryText),
            _Line('Deals Won', '${ase.dealsWon}', colors.success),
            _Line('Revenue', formatInsightAmount(ase.revenue), colors.success),
            _Line('Pipeline', formatInsightAmount(ase.pipeline)),
          ],
        ),
        const SizedBox(height: 12),
        _Lines(
          title: 'Eswari Capital (Finance)',
          icon: Icons.account_balance_wallet_outlined,
          color: colors.accent,
          rows: [
            _Line('Total Customers', '${capital.customersTotal}'),
            _Line(
              'New This Period',
              '${capital.customersPeriod}',
              colors.primaryText,
            ),
            _Line('Total Loans', '${capital.loansTotal}'),
            _Line('Disbursed', '${capital.loansDisbursed}', colors.success),
            _Line(
              'Services Completed',
              '${capital.servicesCompleted}',
              colors.primary,
            ),
          ],
        ),
        if (report?.trend != null) ...[
          const SizedBox(height: 12),
          _Trend(trend: report!.trend!),
        ],
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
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
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConnectsSoftIcon(icon: icon, color: color),
        ],
      ),
    );
  }
}

class _Line {
  const _Line(this.label, this.value, [this.color]);

  final String label;
  final String value;
  final Color? color;
}

class _Lines extends StatelessWidget {
  const _Lines({
    required this.title,
    required this.icon,
    required this.color,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<_Line> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      child: Column(
        children: [
          Row(
            children: [
              ConnectsIcon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    row.value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: row.color ?? colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.trend});

  final UnifiedTrend trend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final leads = trend.leads;
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenue & Activity Trend',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            'Eswari Leads',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: _LeadPainter(
                counts: [for (final point in leads) point.count],
                line: const Color(0xFF3B82F6),
                grid: colors.border,
              ),
            ),
          ),
          if (leads.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final point in leads)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${_day(point.day)} · ${point.count}',
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
          ],
          if (trend.revenue.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'ASE Revenue',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.success,
              ),
            ),
            const SizedBox(height: 8),
            for (final point in trend.revenue)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${_day(point.day)} · ${formatInsightAmount(point.revenue)} · ${point.deals} deals',
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

String _day(DateTime? day) => day == null ? '' : formatDayMonth(day);

class _LeadPainter extends CustomPainter {
  const _LeadPainter({
    required this.counts,
    required this.line,
    required this.grid,
  });

  final List<int> counts;
  final Color line;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTWH(4, 8, size.width - 8, size.height - 16);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = plot.top + plot.height * row / 3;
      final start = Offset(plot.left, y);
      final end = Offset(plot.right, y);
      const dash = 3.0;
      const gap = 3.0;
      final delta = end - start;
      final total = delta.distance;
      if (total == 0) continue;
      final step = delta / total;
      var drawn = 0.0;
      while (drawn < total) {
        final next = (drawn + dash).clamp(0, total).toDouble();
        canvas.drawLine(start + step * drawn, start + step * next, gridPaint);
        drawn = next + gap;
      }
    }
    if (counts.isEmpty) return;
    final maxCount = counts.fold<int>(
      1,
      (max, count) => count > max ? count : max,
    );
    final path = Path();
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
  }

  @override
  bool shouldRepaint(covariant _LeadPainter oldDelegate) =>
      oldDelegate.counts != counts || oldDelegate.line != line;
}

class _Funnel extends StatelessWidget {
  const _Funnel({required this.funnel});

  final UnifiedFunnel? funnel;

  @override
  Widget build(BuildContext context) {
    final data = funnel;
    if (data == null || !data.hasAnything) {
      return const _Empty('No funnel data available.');
    }
    final colors = context.colors;
    final maxStage = data.aseStages.fold<int>(
      1,
      (max, stage) => stage.count > max ? stage.count : max,
    );
    return Column(
      children: [
        if (data.hasAse)
          ConnectsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ASE Technologies — Lead Conversion Funnel',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < data.aseStages.length; index++) ...[
                  if (index > 0) const SizedBox(height: 8),
                  _StageBar(
                    label: data.aseStages[index].label,
                    count: data.aseStages[index].count,
                    max: maxStage,
                    color: _aseColors[index],
                  ),
                ],
              ],
            ),
          ),
        if (data.rates.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConnectsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stage-to-Stage Conversion Rates',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                ConnectsGrid(
                  gap: 8,
                  children: [
                    for (final rate in data.rates)
                      _RateTile(
                        label: rate.label,
                        value: '${formatInsightNumber(rate.rate)}%',
                        highlight: rate.highlight,
                        color: rate.highlight || rate.rate > 50
                            ? colors.success
                            : rate.rate > 25
                            ? colors.caution
                            : colors.danger,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (data.durations.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConnectsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Average Time in Each Stage (Days)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                ConnectsGrid(
                  gap: 8,
                  children: [
                    for (final span in data.durations)
                      _RateTile(
                        label: span.label,
                        value: span.days == null
                            ? 'N/A'
                            : '${formatInsightNumber(span.days!)}d',
                        highlight: span.highlight,
                        color: span.highlight
                            ? colors.primary
                            : colors.textPrimary,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (data.hasCapital) ...[
          const SizedBox(height: 12),
          ConnectsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Eswari Capital — Loan Pipeline',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                if (data.loans.isNotEmpty)
                  ConnectsGrid(
                    gap: 8,
                    children: [
                      for (final loan in data.loans)
                        _CountTile(
                          label: loan.label,
                          count: '${loan.count}',
                          amount: loan.amount > 0
                              ? formatInsightAmount(loan.amount)
                              : null,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
        if (data.hasGroup) ...[
          const SizedBox(height: 12),
          ConnectsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Eswari Group — Lead Status Distribution',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                if (data.groupStages.isNotEmpty)
                  ConnectsGrid(
                    gap: 8,
                    children: [
                      for (final stage in data.groupStages)
                        _CountTile(label: stage.label, count: '${stage.count}'),
                    ],
                  ),
                const SizedBox(height: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.soften(colors.success),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          'Conversion Rate',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatInsightNumber(data.groupRate)}%',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: colors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

const _aseColors = [
  Color(0xFF3B82F6),
  Color(0xFF10B981),
  Color(0xFFF59E0B),
  Color(0xFF8B5CF6),
  Color(0xFFEC4899),
  Color(0xFF06B6D4),
];

class _StageBar extends StatelessWidget {
  const _StageBar({
    required this.label,
    required this.count,
    required this.max,
    required this.color,
  });

  final String label;
  final int count;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8,
            width: double.infinity,
            child: ColoredBox(
              color: colors.raised,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: max == 0 ? 0 : count / max,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RateTile extends StatelessWidget {
  const _RateTile({
    required this.label,
    required this.value,
    required this.color,
    required this.highlight,
  });

  final String label;
  final String value;
  final Color color;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlight ? colors.soften(color) : colors.raised,
        borderRadius: BorderRadius.circular(12),
        border: highlight
            ? Border.all(color: color.withValues(alpha: 0.35))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.25,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.count, this.amount});

  final String label;
  final String count;
  final String? amount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              count,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (amount != null) ...[
              const SizedBox(height: 2),
              Text(
                amount!,
                style: TextStyle(fontSize: 11, color: colors.success),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Scorecards extends StatelessWidget {
  const _Scorecards({required this.people});

  final List<UnifiedScorecard> people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (people.isEmpty) {
      return const _Empty('No employee data available for this period.');
    }
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Showing top ${people.length} employees by activity score',
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        ),
        const SizedBox(height: 8),
        for (var index = 0; index < people.length; index++) ...[
          if (index > 0) const SizedBox(height: 8),
          _Scorecard(rank: index + 1, person: people[index]),
        ],
      ],
    );
  }
}

class _Scorecard extends StatelessWidget {
  const _Scorecard({required this.rank, required this.person});

  final int rank;
  final UnifiedScorecard person;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scoreColor = person.score > 10
        ? colors.success
        : colors.textSecondary;
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$rank',
                style: TextStyle(fontSize: 13, color: colors.textMuted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.name.isEmpty ? 'Employee' : person.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (person.designation.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        person.designation,
                        style: TextStyle(fontSize: 11, color: colors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              ConnectsStatusChip(
                label: formatInsightNumber(person.score),
                color: scoreColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (person.company.isNotEmpty)
                ConnectsStatusChip(
                  label: person.company,
                  color: colors.primaryText,
                ),
              if (person.roleLabel.isNotEmpty)
                Text(
                  person.roleLabel,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ConnectsGrid(
            gap: 8,
            children: [
              _Mini('Leads Created', '${person.leads}'),
              _Mini(
                'Deals Won',
                '${person.deals}',
                person.deals > 0 ? colors.success : null,
              ),
              _Mini(
                'Revenue',
                person.revenue > 0 ? formatInsightAmount(person.revenue) : '-',
                person.revenue > 0 ? colors.success : null,
              ),
              _Mini('Calls', '${person.calls}'),
              _Mini('Tasks Done', '${person.tasks}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini(this.label, this.value, [this.color]);

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: colors.textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color ?? colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _Schedules extends StatelessWidget {
  const _Schedules({required this.ready, required this.schedules});

  final bool ready;
  final List<InsightSchedule> schedules;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Automated Report Schedules',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Configure reports to be emailed to managers automatically',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        const SizedBox(height: 12),
        if (!ready)
          Row(
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Loading schedules...',
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
            ],
          )
        else if (schedules.isEmpty)
          ConnectsCard(
            child: Column(
              children: [
                ConnectsIcon(Icons.mail_outline, size: 28, color: colors.textMuted),
                const SizedBox(height: 8),
                Text(
                  'No report schedules configured yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ],
            ),
          )
        else
          for (var index = 0; index < schedules.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            _ScheduleCard(schedule: schedules[index]),
          ],
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule});

  final InsightSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sent = schedule.lastSent;
    return ConnectsCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.name.isEmpty ? 'Report' : schedule.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  schedule.summary,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
                if (sent != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last: ${formatFullDate(sent)}',
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConnectsStatusChip(
            label: schedule.active ? 'Active' : 'Paused',
            color: schedule.active ? colors.success : colors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
    );
  }
}
