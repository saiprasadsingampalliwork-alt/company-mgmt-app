import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final rate = model.totalCalls == 0
        ? 0
        : (model.answeredCalls * 100) ~/ model.totalCalls;
    return ConnectsPage(
      children: [
        if (model.bannerVisible)
          _AnnouncementBanner(count: model.announcements.length),
        const ConnectsGreeting(),
        const ConnectsGroupLabel('Call activity'),
        ConnectsGrid(
          gap: 8,
          children: [
            ConnectsStatCard(
              label: 'Total calls',
              value: '${model.totalCalls}',
              subtitle: '$rate% answer rate',
              color: colors.success,
              icon: Icons.phone_outlined,
            ),
            ConnectsStatCard(
              label: 'Answered',
              value: '${model.answeredCalls}',
              subtitle: 'Good pace',
              color: colors.success,
              icon: Icons.phone_callback_outlined,
            ),
            ConnectsStatCard(
              label: 'Pending',
              value: '${model.pendingCalls}',
              subtitle: 'Follow up soon',
              color: colors.warning,
              icon: Icons.schedule,
            ),
            ConnectsStatCard(
              label: 'Not answered',
              value: '${model.missedCalls}',
              subtitle: model.missedCalls == 8 ? '3 busy' : 'Retry these calls',
              color: colors.danger,
              icon: Icons.phone_disabled_outlined,
            ),
          ],
        ),
        const ConnectsGroupLabel('Lead pipeline'),
        ConnectsGrid(
          gap: 8,
          children: [
            ConnectsStatCard(
              label: 'Total leads',
              value: '${model.leads.length}',
              subtitle: '${model.newLeads} new',
              color: colors.primaryText,
              icon: Icons.work_outline,
            ),
            ConnectsStatCard(
              label: 'Demo done',
              value: '${model.demoDoneLeads}',
              subtitle: 'This month',
              color: colors.success,
              icon: Icons.check_circle_outline,
            ),
          ],
        ),
        _Panel(
          title: 'Call status',
          icon: Icons.bar_chart_outlined,
          color: colors.success,
          child: _StatusChart(model: model),
        ),
        _Panel(
          title: 'Reminders',
          icon: Icons.notifications_active_outlined,
          color: colors.warning,
          child: _Reminders(model: model),
        ),
        _Panel(
          title: 'Birthdays',
          icon: Icons.card_giftcard_outlined,
          color: colors.accent,
          child: const _Birthdays(),
        ),
      ],
    );
  }
}

class _AnnouncementBanner extends StatelessWidget {
  const _AnnouncementBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    return Dismissible(
      key: const ValueKey('announcement-banner'),
      onDismissed: (_) => model.dismissBanner(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.soften(colors.danger, 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.danger.withValues(alpha: 0.2)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => model.go(AppSection.announcements),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                ConnectsIcon(Icons.campaign_outlined, size: 18, color: colors.danger),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$count new announcements',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colors.danger,
                        ),
                      ),
                      Text(
                        'Working day announcement on 21-08-2026 and ${count - 1} more…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss',
                  visualDensity: VisualDensity.compact,
                  onPressed: model.dismissBanner,
                  icon: ConnectsIcon(Icons.close, size: 16, color: colors.danger),
                ),
              ],
            ),
          ),
        ),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class _StatusChart extends StatelessWidget {
  const _StatusChart({required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = [
      ('Answered', model.answeredCalls, colors.success),
      ('Pending', model.pendingCalls, colors.warning),
      ('Not answered', model.missedCalls, colors.danger),
    ];
    final maxValue = model.totalCalls == 0 ? 1 : model.totalCalls;
    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: row.$3,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(width: 8, height: 8),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 88,
                child: Text(
                  row.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: row.$2 / maxValue,
                    minHeight: 6,
                    backgroundColor: colors.raised,
                    color: row.$3,
                  ),
                ),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${row.$2}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          if (row != rows.last) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Reminders extends StatelessWidget {
  const _Reminders({required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final today = dateOnly(DateTime.now());
    final items = <(IconData, String, String, Color)>[];
    for (final task in model.tasks) {
      if (task.status == 'Completed') continue;
      if (dateOnly(task.due).isAfter(today)) continue;
      items.add((
        Icons.checklist_outlined,
        task.title,
        '${task.company} · ${dueLabel(task.due)}',
        colors.warning,
      ));
    }
    for (final call in model.calls) {
      final followUp = call.followUp;
      if (followUp == null || dateOnly(followUp).isAfter(today)) continue;
      items.add((
        Icons.phone_outlined,
        'Follow up with ${call.name}',
        '${call.company} · ${followUpLabel(followUp)}',
        colors.primaryText,
      ));
    }

    if (items.isEmpty) {
      return Text(
        'No reminders right now.',
        style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
      );
    }

    final visible = items.take(6).toList();
    return Column(
      children: [
        for (var index = 0; index < visible.length; index++) ...[
          if (index > 0) const SizedBox(height: 10),
          _Line(
            leading: _TintedIcon(
              icon: visible[index].$1,
              color: visible[index].$4,
            ),
            title: visible[index].$2,
            detail: visible[index].$3,
          ),
        ],
      ],
    );
  }
}

class _Birthdays extends StatelessWidget {
  const _Birthdays();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const people = [
      ('Nandini Gottipati', '12 Nov'),
      ('Rahul Verma', '20 Nov'),
      ('Meera Das', '2 Dec'),
    ];
    return Column(
      children: [
        for (var index = 0; index < people.length; index++) ...[
          if (index > 0) const SizedBox(height: 10),
          _Line(
            leading: ConnectsAvatar(name: people[index].$1, size: 28),
            title: people[index].$1,
            trailing: Text(
              people[index].$2,
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}

class _TintedIcon extends StatelessWidget {
  const _TintedIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.soften(color, 0.12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: SizedBox(
        width: 28,
        height: 28,
        child: ConnectsIcon(icon, size: 15, color: color),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.leading,
    required this.title,
    this.detail,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String? detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        leading,
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              if (detail != null) ...[
                const SizedBox(height: 1),
                Text(
                  detail!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
