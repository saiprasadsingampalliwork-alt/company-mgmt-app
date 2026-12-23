import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';

/// ASE Technologies home, using the same figures as the website dashboard.
class AdminAseDashboard extends StatelessWidget {
  const AdminAseDashboard({super.key, required this.data});

  final AdminSnapshot data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final calls = data.aseCallCount;
    final answered = _named(data.aseCallStatuses, 'Answered');
    final pending = data.asePendingCalls;
    final missed = _named(data.aseCallStatuses, 'Not Answered');
    final busy = _named(data.aseCallStatuses, 'Busy');
    final skipped = _named(data.aseCallStatuses, 'Not Interested');
    final leads = data.aseLeadCount;
    final fresh = _named(data.aseLeadStatuses, 'New Lead');
    final demos = _named(data.aseLeadStatuses, 'Demo Done');
    final presentations = _named(data.aseLeadStatuses, 'Presentation');
    final answerRate = _percent(answered, calls);
    final conversion = _percent(data.aseConverted, calls);
    final slices = _leadSlices(data.aseLeadStatuses, leads, colors);
    final reminders = _reminders(data.groupLeads);
    final birthdays = [
      ...data.birthdaysToday,
      ...data.birthdaysUpcoming,
    ].take(5).toList();
    return ConnectsPage(
      children: [
        const ConnectsGroupLabel('Call Activity'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Metric(
              label: 'Total Calls',
              value: _commas(calls),
              note: '$answerRate% answer rate',
              color: answerRate >= 50 ? colors.success : colors.danger,
              icon: Icons.phone_outlined,
              destination: 'ase-calls',
            ),
            _Metric(
              label: 'Answered',
              value: _commas(answered),
              note: calls == 0
                  ? 'No calls'
                  : '${_percent(answered, calls)}% of total',
              color: colors.success,
              icon: Icons.check_circle_outline,
              destination: 'ase-calls',
            ),
            _Metric(
              label: 'Pending',
              value: _commas(pending),
              note: pending > 0 ? 'Requires action' : 'All handled',
              color: pending > 0 ? colors.warning : colors.success,
              icon: Icons.schedule,
              destination: 'ase-calls',
            ),
            _Metric(
              label: 'Not Answered',
              value: _commas(missed + busy),
              note: '$missed unanswered + $busy busy',
              color: colors.danger,
              icon: Icons.phone_disabled_outlined,
              destination: 'ase-calls',
            ),
          ],
        ),
        const ConnectsGroupLabel('Lead Pipeline'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Metric(
              label: 'Total Leads',
              value: _commas(leads),
              note: '$conversion% conversion from calls',
              color: conversion >= 10 ? colors.success : colors.danger,
              icon: Icons.people_outline,
              destination: 'ase-leads',
            ),
            _Metric(
              label: 'New Leads',
              value: _commas(fresh),
              note: leads == 0
                  ? 'No leads'
                  : '${_percent(fresh, leads)}% of total',
              color: colors.primary,
              icon: Icons.person_add_alt,
              destination: 'ase-leads',
            ),
            _Metric(
              label: 'Demo Done',
              value: _commas(demos),
              note: leads == 0
                  ? 'No demos'
                  : '${_percent(demos, leads)}% of total',
              color: colors.success,
              icon: Icons.slideshow_outlined,
              destination: 'ase-leads',
            ),
            _Metric(
              label: 'Presentation',
              value: _commas(presentations),
              note: leads == 0
                  ? 'No presentations'
                  : '${_percent(presentations, leads)}% of total',
              color: colors.accent,
              icon: Icons.present_to_all_outlined,
              destination: 'ase-leads',
            ),
          ],
        ),
        _Panel(
          title: 'Lead Status Distribution',
          icon: Icons.donut_large_outlined,
          color: colors.accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Caption('${_commas(leads)} total leads'),
              if (slices.isEmpty)
                Text(
                  'No ASE leads data',
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                )
              else
                _Donut(slices: slices, total: leads),
            ],
          ),
        ),
        _Panel(
          title: 'Call Status Distribution',
          icon: Icons.bar_chart_outlined,
          color: colors.primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Caption('${_commas(calls)} total calls'),
              _Bar(
                label: 'Answered',
                count: answered,
                total: calls,
                color: colors.success,
              ),
              _Bar(
                label: 'Pending',
                count: pending,
                total: calls,
                color: colors.warning,
              ),
              _Bar(
                label: 'Not Answered',
                count: missed,
                total: calls,
                color: colors.danger,
              ),
              _Bar(
                label: 'Busy',
                count: busy,
                total: calls,
                color: colors.caution,
              ),
              _Bar(
                label: 'Not Interested',
                count: skipped,
                total: calls,
                color: colors.textMuted,
                last: true,
              ),
            ],
          ),
        ),
        const ConnectsGroupLabel('Tasks & Follow-ups'),
        ConnectsGrid(
          gap: 8,
          children: [
            _Metric(
              label: 'Total Tasks',
              value: _commas(data.aseTaskCount),
              note: '${data.aseActiveTasks} in progress',
              color: colors.primary,
              icon: Icons.assignment_outlined,
              destination: 'ase-tasks',
            ),
            _Metric(
              label: 'Pending Tasks',
              value: _commas(data.asePendingTasks),
              note: data.asePendingTasks > 0
                  ? 'Requires attention'
                  : 'All handled',
              color: data.asePendingTasks > 0 ? colors.warning : colors.success,
              icon: Icons.pending_actions_outlined,
              destination: 'ase-tasks',
            ),
            _Metric(
              label: "Today's Follow-ups",
              value: _commas(data.aseFollowUps),
              note: data.aseOverdue > 0
                  ? '${data.aseOverdue} overdue'
                  : 'None overdue',
              color: data.aseOverdue > 0 ? colors.danger : colors.success,
              icon: Icons.event_outlined,
              destination: 'ase-calls',
            ),
            _Metric(
              label: 'Conversions',
              value: _commas(data.aseConverted),
              note: '$conversion% conversion rate',
              color: conversion >= 10 ? colors.success : colors.danger,
              icon: Icons.trending_up,
              destination: 'ase-calls',
            ),
          ],
        ),
        if (data.aseTeam.isNotEmpty) _Team(people: data.aseTeam),
        _ReminderBlock(items: reminders),
        _BirthdayBlock(items: birthdays),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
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
    return ConnectsStatCard(
      label: label,
      value: value,
      subtitle: note,
      color: color,
      icon: icon,
      onTap: () => AppScope.of(context).openAdmin(destination),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
    this.action,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  final Widget? action;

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
              ?action,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11, color: context.colors.textMuted),
      ),
    );
  }
}

class _Slice {
  const _Slice(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

class _Donut extends StatelessWidget {
  const _Donut({required this.slices, required this.total});

  final List<_Slice> slices;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ring = SizedBox(
      width: 116,
      height: 116,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(116),
            painter: _DonutPainter(slices: slices),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _commas(total),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  'Total',
                  maxLines: 1,
                  style: TextStyle(fontSize: 10, color: colors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final legend = Column(
      children: [
        for (var index = 0; index < slices.length; index++) ...[
          if (index > 0) const SizedBox(height: 7),
          _Legend(slice: slices[index], total: total),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 280) {
          return Column(children: [ring, const SizedBox(height: 12), legend]);
        }
        return Row(
          children: [
            ring,
            const SizedBox(width: 16),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.slice, required this.total});

  final _Slice slice;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _commas(slice.value),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              TextSpan(
                text: '  ${_percent(slice.value, total)}%',
                style: TextStyle(fontSize: 11.5, color: colors.textMuted),
              ),
            ],
          ),
          maxLines: 1,
          style: const TextStyle(
            fontSize: 12.5,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.slices});

  final List<_Slice> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.value);
    if (total <= 0) return;
    final stroke = size.width * 0.15;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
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
      oldDelegate.slices != slices;
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    this.last = false,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final share = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: Column(
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox(width: 8, height: 8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
                ),
              ),
              Text(
                _commas(count),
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
                  '${_percent(count, total)}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: colors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 5,
              backgroundColor: colors.raised,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Team extends StatelessWidget {
  const _Team({required this.people});

  final List<AseTeammate> people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = people.take(5).toList();
    return _Panel(
      title: 'Team Performance',
      icon: Icons.groups_outlined,
      color: colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Caption('${people.length} team members · Today'),
          for (final person in shown) ...[
            _Line(
              leading: ConnectsAvatar(
                name: person.name.isEmpty ? 'U' : person.name,
                size: 30,
              ),
              title: person.name,
              detail:
                  '${person.callsToday} calls · ${person.answeredToday} answered',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Rate(rate: person.answeredRate),
                  const SizedBox(width: 8),
                  Text(
                    '${person.conversionsThisWeek}↗',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
            ),
            if (person != shown.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _Rate extends StatelessWidget {
  const _Rate({required this.rate});

  final int rate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = rate >= 70
        ? colors.success
        : rate >= 50
        ? colors.caution
        : colors.danger;
    return ConnectsStatusChip(label: '$rate%', color: color);
  }
}

class _ReminderBlock extends StatelessWidget {
  const _ReminderBlock({required this.items});

  final List<AdminCard> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = DateTime.now();
    return _Panel(
      title: 'Reminders',
      icon: Icons.notifications_active_outlined,
      color: colors.warning,
      action: TextButton(
        onPressed: () => AppScope.of(context).openAdmin('group-leads'),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text('View all'),
      ),
      child: items.isEmpty
          ? Text(
              'No reminders set',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            )
          : Column(
              children: [
                for (final item in items.take(3)) ...[
                  if (item != items.first) const SizedBox(height: 10),
                  _ReminderLine(item: item, now: now),
                ],
              ],
            ),
    );
  }
}

class _ReminderLine extends StatelessWidget {
  const _ReminderLine({required this.item, required this.now});

  final AdminCard item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final overdue = _overdue(item.at, now);
    final tone = overdue ? colors.danger : colors.textSecondary;
    final contact = [
      item.phone,
      item.email,
    ].where((part) => part.isNotEmpty).join(' · ');
    return _Line(
      leading: _TintedIcon(
        icon: overdue ? Icons.schedule : Icons.notifications_none_outlined,
        color: overdue ? colors.danger : colors.warning,
      ),
      title: item.title,
      detail: contact.isEmpty ? null : contact,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (item.at != null)
            Text(
              _clock(item.at!),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          const SizedBox(height: 3),
          ConnectsStatusChip(label: _when(item.at, now), color: tone),
        ],
      ),
    );
  }
}

class _BirthdayBlock extends StatelessWidget {
  const _BirthdayBlock({required this.items});

  final List<AdminCard> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Panel(
      title: 'Birthdays',
      icon: Icons.card_giftcard_outlined,
      color: colors.accent,
      child: items.isEmpty
          ? Text(
              'No upcoming birthdays',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            )
          : Column(
              children: [
                for (var index = 0; index < items.length; index++) ...[
                  if (index > 0) const SizedBox(height: 10),
                  _Line(
                    leading: ConnectsAvatar(name: items[index].title, size: 28),
                    title: items[index].title,
                  ),
                ],
              ],
            ),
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

int _named(List<AdminStat> stats, String label) {
  for (final stat in stats) {
    if (stat.label.toLowerCase() == label.toLowerCase()) return stat.count;
  }
  return 0;
}

int _percent(int part, int total) =>
    total == 0 ? 0 : (part / total * 100).round();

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

List<_Slice> _leadSlices(
  List<AdminStat> stats,
  int total,
  ConnectsColors colors,
) {
  const order = [
    'New Lead',
    'Demo Done',
    'Presentation',
    'Quotation',
    'Callback',
  ];
  const palette = {
    'new lead': Color(0xFF6366F1),
    'demo done': Color(0xFF22C55E),
    'presentation': Color(0xFF8B5CF6),
    'quotation': Color(0xFFF59E0B),
    'callback': Color(0xFF06B6D4),
  };
  final slices = <_Slice>[];
  final used = <String>{};
  for (final label in order) {
    final count = _named(stats, label);
    if (count <= 0) continue;
    used.add(label.toLowerCase());
    slices.add(_Slice(label, count, palette[label.toLowerCase()]!));
  }
  for (final stat in stats) {
    if (stat.count <= 0 || used.contains(stat.label.toLowerCase())) continue;
    slices.add(_Slice(stat.label, stat.count, colors.accent));
  }
  final shown = slices.fold<int>(0, (sum, slice) => sum + slice.value);
  if (total > shown) {
    slices.add(_Slice('Other', total - shown, colors.textMuted));
  }
  return slices;
}

List<AdminCard> _reminders(List<AdminCard> leads) {
  final items = leads
      .where(
        (lead) => lead.status.toLowerCase() == 'reminder' && lead.at != null,
      )
      .toList();
  items.sort((a, b) => a.at!.compareTo(b.at!));
  return items;
}

bool _overdue(DateTime? at, DateTime now) {
  if (at == null) return false;
  final local = at.toLocal();
  final sameDay =
      local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  return at.isBefore(now) && !sameDay;
}

String _clock(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $suffix';
}

String _when(DateTime? at, DateTime now) {
  if (at == null) return '';
  if (_overdue(at, now)) return 'Overdue';
  final local = at.toLocal();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return 'Today';
  }
  return 'Upcoming';
}
