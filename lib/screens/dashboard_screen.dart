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
        const ConnectsSectionLabel('Call activity'),
        ConnectsGrid(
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
        const ConnectsSectionLabel('Lead pipeline'),
        ConnectsGrid(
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
        const ConnectsSectionLabel('Call status'),
        _StatusChart(model: model),
        const ConnectsSectionLabel('Reminders'),
        _RemindersCard(model: model),
        const ConnectsSectionLabel('Birthdays'),
        const _BirthdaysCard(),
        if (model.autoRefreshSeconds > 0)
          Text(
            'Auto refresh every ${model.autoRefreshSeconds} seconds',
            style: TextStyle(fontSize: 11, color: colors.textMuted),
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
          color: colors.soften(colors.danger),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.danger.withValues(alpha: 0.3)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => model.go(AppSection.announcements),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
            child: Row(
              children: [
                ConnectsSoftIcon(
                  icon: Icons.warning_amber_rounded,
                  color: colors.danger,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$count new announcements',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.danger,
                        ),
                      ),
                      Text(
                        'Working day announcement on 21-08-2026 and ${count - 1} more…',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss',
                  onPressed: model.dismissBanner,
                  icon: Icon(Icons.close, size: 18, color: colors.danger),
                ),
              ],
            ),
          ),
        ),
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
    return ConnectsCard(
      child: Column(
        children: [
          for (final row in rows) ...[
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    row.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textSecondary),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: row.$2 / maxValue,
                      minHeight: 8,
                      backgroundColor: colors.border,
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (row != rows.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _RemindersCard extends StatelessWidget {
  const _RemindersCard({required this.model});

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
      return ConnectsCard(
        child: Text(
          'No reminders right now.',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
      );
    }

    final visible = items.take(6).toList();
    return ConnectsCard(
      child: Column(
        children: [
          for (var index = 0; index < visible.length; index++) ...[
            if (index > 0) const SizedBox(height: 12),
            Row(
              children: [
                Icon(visible[index].$1, size: 18, color: visible[index].$4),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visible[index].$2,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        visible[index].$3,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BirthdaysCard extends StatelessWidget {
  const _BirthdaysCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const people = [
      ('Nandini Gottipati', '12 Nov'),
      ('Rahul Verma', '20 Nov'),
      ('Meera Das', '2 Dec'),
    ];
    return ConnectsCard(
      child: Column(
        children: [
          for (var index = 0; index < people.length; index++) ...[
            if (index > 0) const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: colors.soften(colors.accent),
                  child: Text(
                    people[index].$1[0],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    people[index].$1,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  people[index].$2,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
