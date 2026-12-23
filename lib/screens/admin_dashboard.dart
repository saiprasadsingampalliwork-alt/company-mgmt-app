import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// Admin home using the same figures as the website admin dashboard.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, required this.data});

  final AdminSnapshot data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final openTasks = data.groupTasks
        .where((task) => task.status.toLowerCase() != 'completed')
        .length;
    final completedTasks = data.groupTasks
        .where((task) => task.status.toLowerCase() == 'completed')
        .length;
    final rate = data.groupLeadCount == 0
        ? 0
        : (completedTasks / data.groupLeadCount * 100).round();
    final team = data.users.where((person) {
      final role = person.role.toLowerCase();
      return role == 'employee' || role == 'manager';
    }).length;
    final newLeads = _namedCount(data.aseLeadStatuses, const [
      'new',
      'new lead',
    ]);
    final capitalInProgress = data.capitalTasks
        .where((task) => task.status.toLowerCase() == 'in progress')
        .length;
    final inquiries = data.loans
        .where((loan) => loan.status.toLowerCase() == 'inquiry')
        .length;
    final pendingServices = data.services
        .where((service) => service.status.toLowerCase() == 'pending')
        .length;
    return ConnectsPage(
      children: [
        if (data.warnings.isNotEmpty)
          const ConnectsCard(
            child: Text(
              'Some feeds did not load. The figures below are the ones that did.',
            ),
          ),
        const ConnectsGreeting(),
        const ConnectsGroupLabel('Eswari Group'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Kpi(
              label: 'Eswari Group Leads',
              value: _commas(data.groupLeadCount),
              note: data.hotLeadCount > 0
                  ? '${_commas(data.hotLeadCount)} hot leads'
                  : 'No hot leads',
              color: colors.primary,
              icon: Icons.people_outline,
              destination: 'group-leads',
            ),
            _Kpi(
              label: 'Eswari Group Tasks',
              value: _commas(data.groupTaskCount),
              note: data.groupTasks.isEmpty
                  ? (data.groupTaskCount > 0 ? 'All tasks' : 'No active tasks')
                  : openTasks > 0
                  ? '${_commas(openTasks)} in progress'
                  : 'No active tasks',
              color: colors.accent,
              icon: Icons.assignment_outlined,
              destination: 'group-tasks',
            ),
            _Kpi(
              label: 'Total Projects',
              value: _commas(data.projectCount),
              note: 'All projects',
              color: colors.primary,
              icon: Icons.apartment_outlined,
              destination: 'group-projects',
            ),
            _Kpi(
              label: 'Conversion Rate',
              value: '$rate%',
              note: data.groupLeadCount > 0 ? 'Based on tasks' : 'No data',
              color: colors.success,
              icon: Icons.trending_up,
              destination: 'group-activity',
            ),
          ],
        ),
        const ConnectsGroupLabel('People'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Kpi(
              label: 'Team Members',
              value: _commas(team),
              note: 'Managers + Staff',
              color: colors.primary,
              icon: Icons.groups_outlined,
              destination: 'system-employees',
            ),
            _Kpi(
              label: 'Pending Leaves',
              value: _commas(data.pendingLeaves),
              note: data.pendingLeaves > 0
                  ? 'Requires attention'
                  : 'No pending',
              color: colors.warning,
              icon: Icons.event_busy_outlined,
              destination: 'common-leaves',
            ),
          ],
        ),
        const ConnectsGroupLabel('ASE Technologies'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Kpi(
              label: 'ASE Leads',
              value: _commas(data.aseLeadCount),
              note: newLeads > 0 ? '${_commas(newLeads)} new' : 'No new leads',
              color: colors.accent,
              icon: Icons.groups_outlined,
              destination: 'ase-leads',
            ),
            _Kpi(
              label: 'ASE Calls',
              value: _commas(data.aseCallCount),
              note: data.asePendingCalls > 0
                  ? '${_commas(data.asePendingCalls)} pending'
                  : 'All handled',
              color: colors.primary,
              icon: Icons.phone_outlined,
              destination: 'ase-calls',
            ),
          ],
        ),
        const ConnectsGroupLabel('Eswari Capital'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Kpi(
              label: 'Capital Loans',
              value: _commas(data.loanCount),
              note: data.loans.isEmpty
                  ? (data.loanCount > 0 ? 'All loans' : 'No new inquiries')
                  : inquiries > 0
                  ? '${_commas(inquiries)} inquiries'
                  : 'No new inquiries',
              color: colors.success,
              icon: Icons.credit_card_outlined,
              destination: 'capital-loans',
            ),
            _Kpi(
              label: 'Capital Services',
              value: _commas(data.serviceCount),
              note: data.services.isEmpty
                  ? (data.serviceCount > 0 ? 'All services' : 'No pending')
                  : pendingServices > 0
                  ? '${_commas(pendingServices)} pending'
                  : 'No pending',
              color: colors.primary,
              icon: Icons.work_outline,
              destination: 'capital-services',
            ),
            _Kpi(
              label: 'Capital Tasks',
              value: _commas(data.capitalTaskCount),
              note: data.capitalTasks.isEmpty
                  ? (data.capitalTaskCount > 0
                        ? 'All tasks'
                        : 'No active tasks')
                  : capitalInProgress > 0
                  ? '${_commas(capitalInProgress)} in progress'
                  : 'No active tasks',
              color: colors.accent,
              icon: Icons.task_alt_outlined,
              destination: 'capital-tasks',
            ),
          ],
        ),
        _Panel(
          title: 'Eswari Group — Leads by Status',
          icon: Icons.filter_alt_outlined,
          color: colors.primary,
          child: _StatusList(
            rows: _tally(data.groupLeads.map((lead) => lead.status), const [
              'Hot',
              'Warm',
              'Cold',
              'New',
              'Not Interested',
              'Reminder',
            ]),
            caption: _partial(data.groupLeads.length, data.groupLeadCount),
            empty: 'No leads came back.',
          ),
        ),
        _Panel(
          title: 'Tasks by Status',
          icon: Icons.assignment_outlined,
          color: colors.accent,
          child: _StatusList(
            rows: _tally(data.groupTasks.map((task) => task.status), const [
              'In Progress',
              'Site Visit',
              'Family Visit',
              'Completed',
              'Rejected',
            ]),
            caption: _partial(data.groupTasks.length, data.groupTaskCount),
            empty: 'No tasks came back.',
          ),
        ),
        _Panel(
          title: 'Projects Overview',
          icon: Icons.apartment_outlined,
          color: colors.primary,
          child: _StatusList(
            pie: false,
            rows: _tally(data.projects.map((project) => project.status), const [
              'Pre Launch',
              'Launch',
              'Under Construction',
              'Mid Stage',
              'Ready to Move',
            ], present: _projectStage),
            caption: _partial(data.projects.length, data.projectCount),
            empty: 'No projects came back.',
          ),
        ),
        _Panel(
          title: 'ASE Technologies — Leads by Status',
          icon: Icons.groups_outlined,
          color: colors.accent,
          child: _StatusList(
            rows: _statRows(data.aseLeadStatuses, const [
              'New Lead',
              'Demo Done',
              'Presentation',
              'Quotation',
              'Custom',
            ]),
            total: data.aseLeadCount,
            caption: data.aseLeadCount == 0
                ? null
                : '${_commas(data.aseLeadCount)} total leads',
            empty: 'No leads came back.',
          ),
        ),
        _Panel(
          title: 'Eswari Capital — Overview',
          icon: Icons.account_balance_outlined,
          color: colors.primary,
          child: _CapitalOverview(data: data),
        ),
        _Panel(
          title: 'Reminders',
          icon: Icons.notifications_active_outlined,
          color: colors.warning,
          child: _Reminders(leads: data.groupLeads),
        ),
        _Panel(
          title: 'Birthdays',
          icon: Icons.card_giftcard_outlined,
          color: colors.accent,
          child: _Birthdays(
            today: data.birthdaysToday,
            upcoming: data.birthdaysUpcoming,
          ),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.value,
    required this.note,
    required this.color,
    required this.icon,
    required this.destination,
  });

  final String label;
  final String value;
  final String note;
  final Color color;
  final IconData icon;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: () => AppScope.of(context).openAdmin(destination),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.soften(color, 0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: ConnectsIcon(icon, size: 13, color: color),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  height: 1.1,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConnectsCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ConnectsIcon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _StatusList extends StatelessWidget {
  const _StatusList({
    required this.rows,
    required this.empty,
    this.caption,
    this.pie = true,
    this.total,
  });

  final List<(String, int)> rows;
  final String empty;
  final String? caption;
  final bool pie;

  /// Book total from the stats payload. Status rows can add up to less.
  final int? total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (rows.isEmpty) {
      return Text(
        empty,
        style: TextStyle(fontSize: 13, color: colors.textSecondary),
      );
    }
    final plotted = rows.fold<int>(0, (sum, row) => sum + row.$2);
    final remainder = total == null ? 0 : total! - plotted;
    final complete = [...rows, if (remainder > 0) ('Other', remainder)];
    final slices = [
      for (var index = 0; index < complete.length; index++)
        _Slice(
          complete[index].$1,
          complete[index].$2,
          _sliceColor(complete[index].$1, index, colors),
        ),
    ];
    return Column(
      children: [
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                caption!,
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
            ),
          ),
        if (pie)
          _DonutChart(slices: slices)
        else
          for (var index = 0; index < slices.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            _Bar(
              label: slices[index].label,
              count: slices[index].value,
              max: slices.fold<int>(0, (max, slice) {
                return slice.value > max ? slice.value : max;
              }),
              color: slices[index].color,
            ),
          ],
      ],
    );
  }
}

class _Slice {
  const _Slice(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({required this.slices});

  final List<_Slice> slices;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.value);
    final single = slices.length == 1;
    return Row(
      children: [
        SizedBox(
          width: 116,
          height: 116,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(116),
                painter: _DonutPainter(slices: slices, filled: single),
              ),
              Padding(
                padding: EdgeInsets.all(single ? 18 : 26),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _commas(single ? slices.first.value : total),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: single ? Colors.white : colors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      single ? slices.first.label : 'Total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: single ? Colors.white : colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              for (var index = 0; index < slices.length; index++) ...[
                if (index > 0) const SizedBox(height: 7),
                _LegendTile(slice: slices[index], total: total),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendTile extends StatelessWidget {
  const _LegendTile({required this.slice, required this.total});

  final _Slice slice;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final percent = total == 0 ? 0 : (slice.value / total * 100).round();
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: slice.color, shape: BoxShape.circle),
          child: const SizedBox(width: 8, height: 8),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            slice.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          _commas(slice.value),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            '$percent%',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11.5,
              color: colors.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.slices, required this.filled});

  final List<_Slice> slices;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.value);
    if (total <= 0) return;
    final center = size.center(Offset.zero);
    if (filled) {
      canvas.drawCircle(
        center,
        size.width / 2,
        Paint()..color = slices.first.color,
      );
      return;
    }
    final stroke = size.width * 0.15;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final rect = Rect.fromCircle(
      center: center,
      radius: size.width / 2 - stroke / 2,
    );
    final gap = slices.length > 1 ? 3 * math.pi / 180 : 0.0;
    var start = -math.pi / 2;
    for (final slice in slices) {
      final sweep = slice.value / total * math.pi * 2;
      paint.color = slice.color;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0.0, sweep - gap),
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.filled != filled;
}

class _CapitalOverview extends StatelessWidget {
  const _CapitalOverview({required this.data});

  final AdminSnapshot data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = data.capitalTaskCount + data.loanCount + data.serviceCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_commas(total)} total records',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        const SizedBox(height: 12),
        _CapitalGroup(
          title: 'Tasks',
          total: data.capitalTaskCount,
          rows: _tally(data.capitalTasks.map((task) => task.status), const [
            'In Progress',
            'Follow Up',
            'Processing',
            'Completed',
            'Rejected',
          ]),
          empty: 'No tasks',
        ),
        const SizedBox(height: 12),
        _CapitalGroup(
          title: 'Loans',
          total: data.loanCount,
          rows: _tally(data.loans.map((loan) => loan.status), const [
            'Inquiry',
            'Under Review',
            'Approved',
            'Disbursed',
            'Rejected',
          ]),
          empty: 'No loans',
        ),
        const SizedBox(height: 12),
        _CapitalGroup(
          title: 'Services',
          total: data.serviceCount,
          rows: _tally(data.services.map((service) => service.status), const [
            'Pending',
            'In Progress',
            'Completed',
            'Rejected',
          ]),
          empty: 'No services',
        ),
      ],
    );
  }
}

class _CapitalGroup extends StatelessWidget {
  const _CapitalGroup({
    required this.title,
    required this.total,
    required this.rows,
    required this.empty,
  });

  final String title;
  final int total;
  final List<(String, int)> rows;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title (${_commas(total)})',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        if (rows.isEmpty && total == 0)
          Text(empty, style: TextStyle(fontSize: 12, color: colors.textMuted))
        else
          for (final row in rows) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(width: 8, height: 8),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      row.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    _commas(row.$2),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      total == 0 ? '' : '${(row.$2 / total * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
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

class _Bar extends StatelessWidget {
  const _Bar({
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
    return Row(
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: colors.raised),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: count <= 0 ? 0 : count / max,
                    child: ColoredBox(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: Text(
            _commas(count),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _Reminders extends StatelessWidget {
  const _Reminders({required this.leads});

  final List<AdminCard> leads;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = DateTime.now();
    final items = _reminderItems(leads, now);
    final overdue = items.where((item) => item.overdue).toList();
    final today = items.where((item) => item.today).toList();
    final upcoming = items
        .where(
          (item) =>
              !item.overdue &&
              !item.today &&
              !item.at.isAfter(now.add(const Duration(days: 7))),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your lead follow-up reminders',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => AppScope.of(context).openAdmin('group-leads'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                ConnectsIcon(
                  Icons.notifications_off_outlined,
                  size: 28,
                  color: colors.textMuted,
                ),
                const SizedBox(height: 6),
                Text(
                  'No reminders set',
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  'Set reminder status on leads to see them here',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
              ],
            ),
          )
        else ...[
          if (overdue.isNotEmpty)
            _ReminderGroup(
              label: 'Overdue (${overdue.length})',
              color: colors.danger,
              icon: Icons.schedule,
              items: overdue,
              limit: 3,
              more: overdue.length > 3
                  ? '+${overdue.length - 3} more overdue reminders'
                  : null,
            ),
          if (today.isNotEmpty) ...[
            if (overdue.isNotEmpty) const SizedBox(height: 12),
            _ReminderGroup(
              label: 'Today (${today.length})',
              color: colors.warning,
              icon: Icons.today_outlined,
              items: today,
              limit: 3,
              more: today.length > 3 ? '+${today.length - 3} more today' : null,
            ),
          ],
          if (upcoming.isNotEmpty) ...[
            if (overdue.isNotEmpty || today.isNotEmpty)
              const SizedBox(height: 12),
            _ReminderGroup(
              label: 'Upcoming (${upcoming.length})',
              color: colors.primary,
              icon: Icons.event_outlined,
              items: upcoming,
              limit: 2,
              more: upcoming.length > 2
                  ? '+${upcoming.length - 2} more upcoming'
                  : null,
            ),
          ],
          if (overdue.isEmpty && today.isEmpty && upcoming.isEmpty)
            Text(
              'Nothing due in the next 7 days.',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
        ],
      ],
    );
  }
}

class _ReminderGroup extends StatelessWidget {
  const _ReminderGroup({
    required this.label,
    required this.color,
    required this.icon,
    required this.items,
    required this.limit,
    required this.more,
  });

  final String label;
  final Color color;
  final IconData icon;
  final List<_ReminderItem> items;
  final int limit;
  final String? more;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = items.take(limit).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ConnectsIcon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final item in shown) ...[
          _ReminderRow(item: item),
          const SizedBox(height: 8),
        ],
        if (more != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Center(
              child: Text(
                more!,
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.item});

  final _ReminderItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = item.overdue
        ? colors.danger
        : item.today
        ? colors.warning
        : item.tomorrow
        ? colors.primary
        : colors.textSecondary;
    final contact = [
      item.lead.phone,
      item.lead.email,
    ].where((part) => part.isNotEmpty).join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.lead.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (contact.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  contact,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _clock(item.at),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.soften(tone, 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.soften(tone, 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  _reminderLabel(item),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tone,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReminderItem {
  const _ReminderItem({
    required this.lead,
    required this.at,
    required this.overdue,
    required this.today,
    required this.tomorrow,
  });

  final AdminCard lead;
  final DateTime at;
  final bool overdue;
  final bool today;
  final bool tomorrow;
}

List<_ReminderItem> _reminderItems(List<AdminCard> leads, DateTime now) {
  final items = <_ReminderItem>[];
  final tomorrow = now.add(const Duration(days: 1));
  for (final lead in leads) {
    final at = lead.at;
    if (at == null || lead.status.toLowerCase() != 'reminder') continue;
    final local = at.toLocal();
    items.add(
      _ReminderItem(
        lead: lead,
        at: at,
        overdue: at.isBefore(now),
        today: isSameDay(local, now),
        tomorrow: isSameDay(local, tomorrow),
      ),
    );
  }
  items.sort((a, b) => a.at.compareTo(b.at));
  return items;
}

String _reminderLabel(_ReminderItem item) {
  if (item.overdue) return 'Overdue';
  if (item.today) return 'Today';
  if (item.tomorrow) return 'Tomorrow';
  final local = item.at.toLocal();
  return '${monthShort[local.month - 1]} ${local.day}';
}

String _clock(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $suffix';
}

class _Birthdays extends StatefulWidget {
  const _Birthdays({required this.today, required this.upcoming});

  final List<AdminCard> today;
  final List<AdminCard> upcoming;

  @override
  State<_Birthdays> createState() => _BirthdaysState();
}

class _BirthdaysState extends State<_Birthdays> {
  bool _upcoming = false;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final people = _upcoming ? widget.upcoming : widget.today;
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.raised,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                _Tab(
                  label: 'Today',
                  selected: !_upcoming,
                  onTap: () => setState(() => _upcoming = false),
                ),
                _Tab(
                  label: 'Upcoming',
                  selected: _upcoming,
                  onTap: () => setState(() => _upcoming = true),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _month = DateTime(_month.year, _month.month - 1);
              }),
              icon: const ConnectsIcon(Icons.chevron_left, size: 20),
            ),
            Expanded(
              child: Text(
                '${monthNames[_month.month - 1]} ${_month.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _month = DateTime(_month.year, _month.month + 1);
              }),
              icon: const ConnectsIcon(Icons.chevron_right, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _MonthGrid(month: _month),
        const SizedBox(height: 12),
        if (people.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              children: [
                ConnectsIcon(
                  Icons.card_giftcard_outlined,
                  size: 28,
                  color: colors.textMuted,
                ),
                const SizedBox(height: 6),
                Text(
                  _upcoming ? 'No upcoming birthdays' : 'No birthdays today',
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ],
            ),
          )
        else
          for (final person in people.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      person.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (person.subtitle.isNotEmpty)
                    Text(
                      person.subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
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
    final light = Theme.of(context).brightness == Brightness.light;
    return Expanded(
      child: Material(
        color: selected ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        elevation: selected && light ? 1 : 0,
        shadowColor: const Color(0x1414281E),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final today = dateOnly(DateTime.now());
    final first = DateTime(month.year, month.month);
    final leading = first.weekday % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final cells = leading + days;
    final rows = (cells / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (final label in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) const SizedBox(height: 4),
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: _DayCell(
                    day: row * 7 + column - leading + 1,
                    days: days,
                    month: month,
                    today: today,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.days,
    required this.month,
    required this.today,
  });

  final int day;
  final int days;
  final DateTime month;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (day < 1 || day > days) return const SizedBox(height: 32);
    final date = DateTime(month.year, month.month, day);
    final current = isSameDay(date, today);
    return SizedBox(
      height: 32,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: current ? colors.primary : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                  color: current ? Colors.white : colors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<(String, int)> _tally(
  Iterable<String> statuses,
  List<String> order, {
  String Function(String status)? present,
}) {
  final counts = <String, int>{};
  for (final status in statuses) {
    final label = present == null ? status : present(status);
    if (label.isEmpty) continue;
    counts[label] = (counts[label] ?? 0) + 1;
  }
  return _orderedCounts(counts, order);
}

List<(String, int)> _statRows(List<AdminStat> stats, List<String> order) {
  final counts = <String, int>{
    for (final stat in stats)
      if (stat.label.isNotEmpty) stat.label: stat.count,
  };
  return _orderedCounts(counts, order);
}

List<(String, int)> _orderedCounts(
  Map<String, int> counts,
  List<String> order,
) {
  final used = <String>{};
  final rows = <(String, int)>[];
  for (final label in order) {
    MapEntry<String, int>? match;
    for (final entry in counts.entries) {
      if (entry.key.toLowerCase() == label.toLowerCase()) {
        match = entry;
        break;
      }
    }
    if (match == null || match.value <= 0) continue;
    rows.add((label, match.value));
    used.add(match.key.toLowerCase());
  }
  final extras =
      counts.keys.where((label) => !used.contains(label.toLowerCase())).toList()
        ..sort();
  for (final label in extras) {
    final count = counts[label] ?? 0;
    if (count > 0) rows.add((label, count));
  }
  return rows;
}

String _projectStage(String status) {
  if (status.toLowerCase() == 'ready to go') return 'Ready to Move';
  return status;
}

int _namedCount(List<AdminStat> stats, List<String> names) {
  final wanted = names.map((name) => name.toLowerCase()).toSet();
  for (final stat in stats) {
    if (wanted.contains(stat.label.toLowerCase())) return stat.count;
  }
  return 0;
}

String? _partial(int loaded, int total) {
  if (loaded <= 0 || loaded >= total) return null;
  return 'Latest ${_commas(loaded)} of ${_commas(total)}';
}

Color _hsl(num hue, num saturation, num lightness) => HSLColor.fromAHSL(
  1,
  hue.toDouble(),
  saturation / 100,
  lightness / 100,
).toColor();

Color _sliceColor(String label, int index, ConnectsColors colors) {
  final named = <String, Color>{
    'hot': _hsl(152, 69, 31),
    'warm': _hsl(45, 93, 47),
    'cold': _hsl(217, 91, 60),
    'new': _hsl(271, 81, 56),
    'not interested': _hsl(220, 9, 46),
    'reminder': _hsl(271, 81, 56),
    'in progress': _hsl(217, 91, 60),
    'site visit': _hsl(271, 81, 56),
    'family visit': _hsl(25, 95, 53),
    'completed': _hsl(152, 69, 31),
    'rejected': _hsl(220, 9, 46),
    'new lead': const Color(0xFF6366F1),
    'demo done': const Color(0xFF8B5CF6),
    'presentation': const Color(0xFF06B6D4),
    'quotation': const Color(0xFFF59E0B),
    'custom': const Color(0xFF6B7280),
    'other': _hsl(220, 14, 75),
  };
  final match = named[label.toLowerCase()];
  if (match != null) return match;
  final fallback = [
    colors.primary,
    colors.accent,
    colors.warning,
    colors.success,
    colors.danger,
    colors.caution,
  ];
  return fallback[index % fallback.length];
}

String _commas(int value) {
  final text = value.abs().toString();
  final buffer = StringBuffer();
  if (value < 0) buffer.write('-');
  for (var index = 0; index < text.length; index++) {
    final remaining = text.length - index;
    if (index > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(text[index]);
  }
  return buffer.toString();
}
