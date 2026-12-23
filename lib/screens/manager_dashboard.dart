import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// Company home for a manager. The figures are that company's own book.
class ManagerDashboard extends StatelessWidget {
  const ManagerDashboard({super.key, required this.data});

  final AdminSnapshot data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final company = data.companyName.isEmpty
        ? 'your company'
        : data.companyName;
    final open = AppScope.of(context).openStaff;
    final board = _board(data);
    final team = data
        .peopleIn(data.companyName)
        .where((person) => person.role.toLowerCase() == 'employee')
        .toList();
    return ConnectsPage(
      children: [
        const ConnectsGreeting(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            'Monitor your team at $company',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
          ),
        ),
        const ConnectsGroupLabel('Key figures'),
        ConnectsGrid(
          gap: 8,
          children: [
            for (final tile in board.tiles)
              ConnectsStatCard(
                label: tile.label,
                value: tile.value,
                subtitle: tile.subtitle,
                icon: tile.icon,
                color: tile.color,
                onTap: () => open(tile.destination),
              ),
          ],
        ),
        const ConnectsGroupLabel('Team insights'),
        ConnectsCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var index = 0; index < board.links.length; index++) ...[
                if (index > 0)
                  Divider(height: 1, indent: 52, color: colors.border),
                _LinkRow(
                  label: board.links[index].label,
                  subtitle: board.links[index].subtitle,
                  icon: board.links[index].icon,
                  color: board.links[index].color,
                  onTap: () => open(board.links[index].destination),
                ),
              ],
            ],
          ),
        ),
        _Reminders(events: _events(data)),
        _TeamCalendar(events: _events(data)),
        _StatusCard(
          title: board.leadTitle,
          icon: Icons.filter_alt_outlined,
          color: colors.primary,
          slices: board.leads,
          empty: board.leadEmpty,
        ),
        _StatusCard(
          title: board.taskTitle,
          icon: Icons.fact_check_outlined,
          color: colors.accent,
          slices: board.tasks,
          empty: board.taskEmpty,
        ),
        _Performance(calls: board.calls, team: team),
      ],
    );
  }
}

class _Board {
  const _Board({
    required this.tiles,
    required this.links,
    required this.leadTitle,
    required this.leads,
    required this.leadEmpty,
    required this.taskTitle,
    required this.tasks,
    required this.taskEmpty,
    required this.calls,
  });

  final List<_TileData> tiles;
  final List<_LinkData> links;
  final String leadTitle;
  final List<_Slice> leads;
  final String leadEmpty;
  final String taskTitle;
  final List<_Slice> tasks;
  final String taskEmpty;
  final List<_DayCall> calls;
}

class _TileData {
  const _TileData({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.destination,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String destination;
}

class _LinkData {
  const _LinkData({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.destination,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String destination;
}

class _Slice {
  const _Slice(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

class _DayCall {
  const _DayCall({
    required this.assigneeId,
    required this.answered,
    required this.converted,
  });

  final int? assigneeId;
  final bool answered;
  final bool converted;
}

_Board _board(AdminSnapshot data) {
  return switch (data.companyName) {
    'Eswari Capital' => _capital(data),
    'ASE Technologies' => _ase(data),
    _ => _group(data),
  };
}

_Board _group(AdminSnapshot data) {
  final activeProjects = data.projectRecords
      .where((project) => _activeProjects.contains(project.status))
      .length;
  final activeTasks = data.groupTaskRecords
      .where((task) => !_closedTasks.contains(task.status))
      .length;
  final pending = data.leaveRequests
      .where((leave) => leave.rawStatus == 'pending')
      .length;
  final now = DateTime.now();
  final calls = [
    for (final call in data.groupCallRecords)
      if (call.calledOn(now))
        _DayCall(
          assigneeId: call.assigneeId,
          answered: call.status == 'answered',
          converted: call.converted,
        ),
  ];
  return _Board(
    tiles: [
      _TileData(
        label: 'Projects',
        value: '${data.projectCount}',
        subtitle: '$activeProjects active',
        icon: Icons.apartment_outlined,
        color: const Color(0xFF124DA3),
        destination: 'group-projects',
      ),
      _TileData(
        label: 'Total Leads',
        value: '${data.groupLeadCount}',
        subtitle: 'Created by team',
        icon: Icons.assignment_outlined,
        color: const Color(0xFF0F9D8A),
        destination: 'group-leads',
      ),
      _TileData(
        label: 'Active Tasks',
        value: '$activeTasks',
        subtitle: 'In progress',
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF0F9D8A),
        destination: 'group-tasks',
      ),
      _TileData(
        label: 'Pending Leaves',
        value: '$pending',
        subtitle: 'Awaiting approval',
        icon: Icons.event_busy_outlined,
        color: const Color(0xFFF5A623),
        destination: 'common-leaves',
      ),
    ],
    links: const [
      _LinkData(
        label: 'Employee Reports',
        subtitle: 'Performance insights',
        icon: Icons.bar_chart,
        color: Color(0xFF1F9D55),
        destination: 'group-reports',
      ),
      _LinkData(
        label: 'Employee Activity',
        subtitle: 'Recent actions',
        icon: Icons.monitor_heart_outlined,
        color: Color(0xFF9333EA),
        destination: 'group-activity',
      ),
    ],
    leadTitle: 'Team Leads by Status',
    leads: _counted(
      data.groupLeadRecords.map((lead) => lead.status),
      _groupLeadOrder,
      _groupLeadColors,
      (status) => _groupLeadLabels[status] ?? _plain(status),
    ),
    leadEmpty: 'No leads yet',
    taskTitle: 'Team Tasks by Status',
    tasks: _counted(
      data.groupTaskRecords
          .where((task) => !_closedTasks.contains(task.status))
          .map((task) => task.status),
      _groupTaskOrder,
      _groupTaskColors,
      (status) => _groupTaskLabels[status] ?? _plain(status),
    ),
    taskEmpty: 'No active tasks',
    calls: calls,
  );
}

_Board _ase(AdminSnapshot data) {
  final pending = data.leaveRequests
      .where((leave) => leave.rawStatus == 'pending')
      .length;
  final activeTasks = data.aseTaskRecords
      .where((task) => task.status != 'completed' && task.status != 'rejected')
      .length;
  final now = DateTime.now();
  final calls = [
    for (final call in data.aseCallRecords)
      if (_sameDay(call.createdAt, now))
        _DayCall(
          assigneeId: call.assigneeId,
          answered: call.status == 'answered',
          converted: call.converted,
        ),
  ];
  return _Board(
    tiles: [
      _TileData(
        label: 'Total Calls',
        value: '${data.aseCallCount}',
        subtitle: 'ASE Technologies',
        icon: Icons.phone_outlined,
        color: const Color(0xFF124DA3),
        destination: 'ase-calls',
      ),
      _TileData(
        label: 'Total Leads',
        value: '${data.aseLeadCount}',
        subtitle: 'Created by team',
        icon: Icons.assignment_outlined,
        color: const Color(0xFF0F9D8A),
        destination: 'ase-leads',
      ),
      _TileData(
        label: 'Active Tasks',
        value: '$activeTasks',
        subtitle: 'In progress',
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF0F9D8A),
        destination: 'ase-tasks',
      ),
      _TileData(
        label: 'Pending Leaves',
        value: '$pending',
        subtitle: 'Awaiting approval',
        icon: Icons.event_busy_outlined,
        color: const Color(0xFFF5A623),
        destination: 'common-leaves',
      ),
    ],
    links: const [
      _LinkData(
        label: 'Employee Reports',
        subtitle: 'Performance insights',
        icon: Icons.bar_chart,
        color: Color(0xFF1F9D55),
        destination: 'ase-reports',
      ),
      _LinkData(
        label: 'Employee Activity',
        subtitle: 'Recent actions',
        icon: Icons.monitor_heart_outlined,
        color: Color(0xFF9333EA),
        destination: 'ase-activity',
      ),
    ],
    leadTitle: 'Team Leads by Status',
    leads: [
      for (final stat in data.aseLeadStatuses)
        if (stat.count > 0)
          _Slice(stat.label, stat.count, _aseLeadColor(stat.label)),
    ],
    leadEmpty: 'No leads yet',
    taskTitle: 'Team Tasks by Status',
    tasks: _counted(
      data.aseTaskRecords.map((task) => task.status),
      const ['in_progress', 'completed', 'rejected'],
      _groupTaskColors,
      _plain,
    ),
    taskEmpty: 'No tasks yet',
    calls: calls,
  );
}

_Board _capital(AdminSnapshot data) {
  final pending = data.leaveRequests
      .where((leave) => leave.rawStatus == 'pending')
      .length;
  final activeTasks = data.capitalTaskRecords
      .where((task) => task.status != 'completed' && task.status != 'rejected')
      .length;
  return _Board(
    tiles: [
      _TileData(
        label: 'Calls',
        value: '${data.capitalCallCount}',
        subtitle: 'Eswari Capital',
        icon: Icons.phone_outlined,
        color: const Color(0xFF124DA3),
        destination: 'capital-calls',
      ),
      _TileData(
        label: 'Loans',
        value: '${data.loanCount}',
        subtitle: 'Loan book',
        icon: Icons.account_balance_outlined,
        color: const Color(0xFF0F9D8A),
        destination: 'capital-loans',
      ),
      _TileData(
        label: 'Services',
        value: '${data.serviceCount}',
        subtitle: 'Open services',
        icon: Icons.description_outlined,
        color: const Color(0xFF9333EA),
        destination: 'capital-services',
      ),
      _TileData(
        label: 'Active Tasks',
        value: '$activeTasks',
        subtitle: 'In progress',
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF0F9D8A),
        destination: 'capital-tasks',
      ),
      _TileData(
        label: 'Pending Leaves',
        value: '$pending',
        subtitle: 'Awaiting approval',
        icon: Icons.event_busy_outlined,
        color: const Color(0xFFF5A623),
        destination: 'common-leaves',
      ),
    ],
    links: const [
      _LinkData(
        label: 'Employee Reports',
        subtitle: 'Performance insights',
        icon: Icons.bar_chart,
        color: Color(0xFF1F9D55),
        destination: 'capital-reports',
      ),
    ],
    leadTitle: 'Loans by Status',
    leads: _counted(
      data.loanRecords.map((loan) => loan.status),
      const ['pending', 'approved', 'disbursed', 'rejected', 'closed'],
      _groupLeadColors,
      _plain,
    ),
    leadEmpty: 'No loans yet',
    taskTitle: 'Tasks by Status',
    tasks: _counted(
      data.capitalTaskRecords.map((task) => task.status),
      const ['pending', 'in_progress', 'completed', 'rejected'],
      _groupTaskColors,
      _plain,
    ),
    taskEmpty: 'No tasks yet',
    calls: const [],
  );
}

const _activeProjects = {
  'launch',
  'under_construction',
  'mid_stage',
  'ready_to_go',
  'active',
};

const _closedTasks = {'completed', 'rejected'};

const _groupLeadOrder = [
  'hot',
  'warm',
  'new',
  'cold',
  'reminder',
  'not_interested',
];

const _groupLeadLabels = {
  'hot': 'Hot',
  'warm': 'Warm',
  'new': 'New',
  'cold': 'Cold',
  'reminder': 'Reminder',
  'not_interested': 'Not Interested',
};

const _groupLeadColors = {
  'hot': Color(0xFF1F9D55),
  'warm': Color(0xFFF97316),
  'new': Color(0xFF9333EA),
  'cold': Color(0xFF124DA3),
  'reminder': Color(0xFFD49A00),
  'not_interested': Color(0xFFE5383B),
};

const _groupTaskOrder = [
  'in_progress',
  'site_visit',
  'family_visit',
  'perfect_family_visit',
];

const _groupTaskLabels = {
  'in_progress': 'In Progress',
  'site_visit': 'Site Visit',
  'family_visit': 'Family Visit',
  'perfect_family_visit': 'Perfect Family Visit',
};

const _groupTaskColors = {
  'in_progress': Color(0xFF124DA3),
  'site_visit': Color(0xFF9333EA),
  'family_visit': Color(0xFFF97316),
  'perfect_family_visit': Color(0xFF1F9D55),
  'completed': Color(0xFF1F9D55),
  'rejected': Color(0xFFE5383B),
  'pending': Color(0xFFD49A00),
};

List<_Slice> _counted(
  Iterable<String> statuses,
  List<String> order,
  Map<String, Color> colors,
  String Function(String status) label,
) {
  final counts = <String, int>{};
  for (final status in statuses) {
    final key = status.trim().toLowerCase();
    if (key.isEmpty) continue;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final keys = [
    for (final status in order)
      if ((counts[status] ?? 0) > 0) status,
    for (final status in counts.keys)
      if (!order.contains(status)) status,
  ];
  return [
    for (final status in keys)
      _Slice(
        label(status),
        counts[status] ?? 0,
        colors[status] ?? const Color(0xFF124DA3),
      ),
  ];
}

Color _aseLeadColor(String label) {
  return switch (label.toLowerCase()) {
    'new' || 'new lead' => const Color(0xFF9333EA),
    'demo done' => const Color(0xFF1F9D55),
    'presentation' => const Color(0xFF124DA3),
    'quotation' => const Color(0xFFF97316),
    _ => const Color(0xFF0F9D8A),
  };
}

String _plain(String status) {
  if (status.isEmpty) return 'Other';
  final words = status.split('_').where((part) => part.isNotEmpty);
  return words
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

bool _sameDay(DateTime? moment, DateTime day) {
  if (moment == null) return false;
  final local = moment.toLocal();
  return local.year == day.year &&
      local.month == day.month &&
      local.day == day.day;
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.soften(color, 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SizedBox(
                width: 34,
                height: 34,
                child: Center(
                  child: ConnectsIcon(icon, size: 20, color: color),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                  ),
                ],
              ),
            ),
            ConnectsIcon(
              Icons.chevron_right,
              size: 18,
              color: colors.textMuted,
            ),
          ],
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
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConnectsCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ConnectsIcon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.slices,
    required this.empty,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<_Slice> slices;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.value);
    return _Panel(
      title: title,
      icon: icon,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            total == 0 ? empty : '$total total',
            style: TextStyle(fontSize: 11, color: colors.textMuted),
          ),
          if (total > 0) ...[
            const SizedBox(height: 10),
            _DonutChart(slices: slices, total: total),
          ],
        ],
      ),
    );
  }
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({required this.slices, required this.total});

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
            painter: _DonutPainter(slices),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$total',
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
                  overflow: TextOverflow.ellipsis,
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
          _LegendTile(slice: slices[index], total: total),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 250) {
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

class _LegendTile extends StatelessWidget {
  const _LegendTile({required this.slice, required this.total});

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
            maxLines: 2,
            style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${slice.value}',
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
            '${_share(slice.value, total)}%',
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

class _Performance extends StatelessWidget {
  const _Performance({required this.calls, required this.team});

  final List<_DayCall> calls;
  final List<AdminPerson> team;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final answered = calls.where((call) => call.answered).length;
    final converted = calls.where((call) => call.converted).length;
    final shown = team.take(8).toList();
    return _Panel(
      title: 'Team Performance',
      icon: Icons.insights_outlined,
      color: colors.success,
      trailing: Text(
        'Today',
        style: TextStyle(fontSize: 11.5, color: colors.textMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Figure(
                value: '${calls.length}',
                label: 'Calls Today',
                color: colors.primaryText,
              ),
              const SizedBox(width: 8),
              _Figure(
                value: '${_share(answered, calls.length)}%',
                label: 'Answer Rate',
                color: colors.success,
              ),
              const SizedBox(width: 8),
              _Figure(
                value: '$converted',
                label: 'Conversions',
                color: colors.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (team.isEmpty)
            Text(
              'No employees are assigned to your team.',
              style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
            )
          else
            for (var index = 0; index < shown.length; index++) ...[
              if (index > 0) const SizedBox(height: 8),
              Row(
                children: [
                  ConnectsAvatar(name: shown[index].name, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      shown[index].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_forPerson(calls, shown[index].recordId)} today',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _Figure extends StatelessWidget {
  const _Figure({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.soften(color, 0.08),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.slices);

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

class _Mark {
  const _Mark({
    required this.day,
    required this.title,
    required this.detail,
    required this.reminder,
  });

  final DateTime day;
  final String title;
  final String detail;
  final bool reminder;
}

List<_Mark> _events(AdminSnapshot data) {
  final marks = <_Mark>[];
  void add(DateTime? at, String title, String detail, bool reminder) {
    if (at == null || title.trim().isEmpty) return;
    final local = at.toLocal();
    marks.add(
      _Mark(
        day: DateTime(local.year, local.month, local.day),
        title: title,
        detail: detail,
        reminder: reminder,
      ),
    );
  }

  switch (data.companyName) {
    case 'Eswari Capital':
      for (final task in data.capitalTaskRecords) {
        add(task.due, task.title, 'Task deadline', false);
      }
    case 'ASE Technologies':
      for (final lead in data.aseLeadRecords) {
        if (lead.followUp == null) continue;
        final name = lead.contact.isEmpty ? lead.company : lead.contact;
        add(lead.followUp, name, lead.phone, true);
      }
      for (final task in data.aseTaskRecords) {
        add(task.due, task.title, 'Task deadline', false);
      }
    default:
      for (final lead in data.groupLeadRecords) {
        if (lead.status.toLowerCase() != 'reminder' || lead.followUp == null) {
          continue;
        }
        add(lead.followUp, lead.name, lead.phone, true);
      }
      for (final task in data.groupTaskRecords) {
        add(task.visitDate, task.name, 'Task deadline', false);
      }
  }
  marks.sort((a, b) {
    final byDay = a.day.compareTo(b.day);
    if (byDay != 0) return byDay;
    if (a.reminder != b.reminder) return a.reminder ? -1 : 1;
    return a.title.compareTo(b.title);
  });
  return marks;
}

class _Reminders extends StatelessWidget {
  const _Reminders({required this.events});

  final List<_Mark> events;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reminders = events.where((event) => event.reminder).toList();
    final now = dateOnly(DateTime.now());
    final shown = reminders.take(8).toList();
    return _Panel(
      title: 'Reminders',
      icon: Icons.notifications_active_outlined,
      color: colors.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your lead follow-up reminders',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 10),
          if (reminders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Column(
                  children: [
                    ConnectsIcon(
                      Icons.notifications_none_outlined,
                      size: 24,
                      color: colors.textMuted,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No reminders set',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Set reminder status on leads to see them here',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else
            for (var index = 0; index < shown.length; index++) ...[
              if (index > 0) const SizedBox(height: 10),
              _ReminderRow(event: shown[index], now: now),
            ],
        ],
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.event, required this.now});

  final _Mark event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final overdue = event.day.isBefore(now);
    final tone = overdue ? colors.danger : colors.accent;
    return Row(
      children: [
        ConnectsAvatar(name: event.title, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (event.detail.isNotEmpty)
                Text(
                  event.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.soften(tone, 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            child: Text(
              overdue
                  ? 'Overdue'
                  : isSameDay(event.day, now)
                  ? 'Today'
                  : formatDayMonth(event.day),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tone,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TeamCalendar extends StatefulWidget {
  const _TeamCalendar({required this.events});

  final List<_Mark> events;

  @override
  State<_TeamCalendar> createState() => _TeamCalendarState();
}

class _TeamCalendarState extends State<_TeamCalendar> {
  late DateTime _month;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = dateOnly(DateTime.now());
    final upcoming = widget.events
        .where((event) => !event.day.isBefore(now))
        .length;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = DateTime(_month.year, _month.month, 1).weekday % 7;
    final chosen = _selected;
    final shown = chosen == null
        ? const <_Mark>[]
        : widget.events.where((event) => isSameDay(event.day, chosen)).toList();
    return _Panel(
      title: 'Team Calendar',
      icon: Icons.calendar_month_outlined,
      color: colors.primary,
      trailing: TextButton(
        onPressed: () => setState(() {
          _month = DateTime(now.year, now.month);
          _selected = now;
        }),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text('Today'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$upcoming upcoming events',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Dot(color: colors.accent),
                  const SizedBox(width: 6),
                  Text(
                    'Reminders',
                    style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Dot(color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Task Deadlines',
                    style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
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
          Row(
            children: [
              for (final label in const [
                'Su',
                'Mo',
                'Tu',
                'We',
                'Th',
                'Fr',
                'Sa',
              ])
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var row = 0; row < 6; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _dayCell(
                      index: row * 7 + column,
                      leading: leading,
                      days: days,
                      now: now,
                      colors: colors,
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (chosen == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Column(
                  children: [
                    ConnectsIcon(
                      Icons.calendar_today_outlined,
                      size: 22,
                      color: colors.textMuted,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Select a date',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Click on a date to view scheduled events',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else if (shown.isEmpty)
            Text(
              'Nothing scheduled on ${formatDayMonth(chosen)}',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            )
          else
            for (final event in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    _Dot(
                      color: event.reminder ? colors.accent : colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      event.reminder ? 'Reminder' : 'Task',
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
    );
  }

  Widget _dayCell({
    required int index,
    required int leading,
    required int days,
    required DateTime now,
    required ConnectsColors colors,
  }) {
    final dayNumber = index - leading + 1;
    if (dayNumber < 1 || dayNumber > days) return const SizedBox(height: 40);
    final day = DateTime(_month.year, _month.month, dayNumber);
    final today = isSameDay(day, now);
    final selected = _selected != null && isSameDay(day, _selected!);
    final marks = widget.events.where((event) => isSameDay(event.day, day));
    final hasReminder = marks.any((event) => event.reminder);
    final hasTask = marks.any((event) => !event.reminder);
    return InkWell(
      onTap: () => setState(() => _selected = day),
      customBorder: const CircleBorder(),
      child: SizedBox(
        height: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: today ? colors.primary : null,
                shape: BoxShape.circle,
                border: selected && !today
                    ? Border.all(color: colors.primary, width: 1.4)
                    : null,
              ),
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: today ? Colors.white : colors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              height: 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (hasReminder) _Dot(color: colors.accent, size: 4),
                  if (hasReminder && hasTask) const SizedBox(width: 2),
                  if (hasTask) _Dot(color: colors.primary, size: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

int _share(int part, int total) {
  if (total <= 0) return 0;
  return (part / total * 100).round();
}

int _forPerson(List<_DayCall> calls, int? id) {
  if (id == null) return 0;
  return calls.where((call) => call.assigneeId == id).length;
}
