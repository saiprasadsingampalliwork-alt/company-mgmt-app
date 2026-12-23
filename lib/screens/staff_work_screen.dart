import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../models/staff_nav.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'manager_dashboard.dart';

/// Personal home for an employee. A manager still opens the company board.
class StaffWorkScreen extends StatelessWidget {
  const StaffWorkScreen({super.key, required this.data});

  final AdminSnapshot data;

  @override
  Widget build(BuildContext context) {
    if (data.isManager) return ManagerDashboard(data: data);
    final colors = context.colors;
    final books = StaffBooks(data);
    final open = AppScope.of(context).openStaff;
    final board = _board(data, books);
    final leaves = books.myLeaves;
    return ConnectsPage(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConnectsGreeting(name: data.firstName),
            if (data.companyName.isNotEmpty) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Text(
                  'Your work at ${data.companyName}',
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ),
            ],
          ],
        ),
        const ConnectsGroupLabel('Key figures'),
        ConnectsGrid(
          children: [
            for (final tile in board)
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
        const ConnectsGroupLabel('Leave Statistics'),
        _LeaveStatistics(leaves: leaves, onOpen: () => open('common-leaves')),
      ],
    );
  }
}

class _Tile {
  const _Tile({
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

List<_Tile> _board(AdminSnapshot data, StaffBooks books) {
  final leaves = books.myLeaves;
  final pendingLeaves = leaves
      .where((leave) => leave.rawStatus == 'pending')
      .length;
  final leave = _Tile(
    label: 'Leave Status',
    value: pendingLeaves == 0 ? 'All Clear' : '$pendingLeaves',
    subtitle: pendingLeaves == 0
        ? 'No pending requests'
        : pendingLeaves == 1
        ? 'Pending request'
        : 'Pending requests',
    icon: Icons.event_available_outlined,
    color: const Color(0xFFD49A00),
    destination: 'common-leaves',
  );
  return switch (data.companyName) {
    'Eswari Capital' => [
      _countTile(
        label: 'My Loans',
        count: books.myLoans.length,
        empty: 'No loans',
        filled: 'Assigned to you',
        icon: Icons.account_balance_outlined,
        color: const Color(0xFF9333EA),
        destination: 'capital-loans',
      ),
      _callTile(
        label: 'Calls',
        total: books.myCapitalCalls.length,
        pending: books.myCapitalCalls
            .where((call) => call.status == 'pending')
            .length,
        destination: 'capital-calls',
      ),
      _Tile(
        label: 'Reminders',
        value: '0',
        subtitle: 'No reminders',
        icon: Icons.notifications_none_outlined,
        color: const Color(0xFF124DA3),
        destination: 'capital-tasks',
      ),
      leave,
    ],
    'Eswari Group' => [
      _leadTile(
        label: 'My Leads',
        total: books.myGroupLeads.length,
        fresh: books.myGroupLeads.where((lead) => _fresh(lead.status)).length,
        destination: 'group-leads',
      ),
      _callTile(
        label: 'Calls',
        total: books.myGroupCalls.length,
        pending: books.myGroupCalls
            .where((call) => call.status == 'pending')
            .length,
        destination: 'group-calls',
      ),
      _reminderTile(
        books.myGroupLeads
            .where(
              (lead) =>
                  lead.status.toLowerCase() == 'reminder' &&
                  lead.followUp != null,
            )
            .length,
        'group-leads',
      ),
      leave,
    ],
    _ => [
      _leadTile(
        label: 'My ASE Leads',
        total: books.myAseLeads.length,
        fresh: books.myAseLeads.where((lead) => _fresh(lead.status)).length,
        destination: 'ase-leads',
      ),
      _callTile(
        label: 'ASE Calls',
        total: books.myAseCalls.length,
        pending: books.myAseCalls
            .where((call) => call.status == 'pending')
            .length,
        destination: 'ase-calls',
      ),
      _reminderTile(
        books.myAseLeads.where((lead) => lead.followUp != null).length,
        'ase-leads',
      ),
      leave,
    ],
  };
}

bool _fresh(String status) {
  final value = status.toLowerCase();
  return value == 'new' || value == 'new lead';
}

_Tile _leadTile({
  required String label,
  required int total,
  required int fresh,
  required String destination,
}) {
  return _Tile(
    label: label,
    value: '$total',
    subtitle: fresh > 0 ? '$fresh new' : 'No new leads',
    icon: Icons.work_outline,
    color: const Color(0xFF9333EA),
    destination: destination,
  );
}

_Tile _callTile({
  required String label,
  required int total,
  required int pending,
  required String destination,
}) {
  return _Tile(
    label: label,
    value: '$total',
    subtitle: pending > 0 ? '$pending pending' : 'All handled',
    icon: Icons.phone_outlined,
    color: const Color(0xFF0F9D8A),
    destination: destination,
  );
}

_Tile _countTile({
  required String label,
  required int count,
  required String empty,
  required String filled,
  required IconData icon,
  required Color color,
  required String destination,
}) {
  return _Tile(
    label: label,
    value: '$count',
    subtitle: count == 0 ? empty : filled,
    icon: icon,
    color: color,
    destination: destination,
  );
}

_Tile _reminderTile(int count, String destination) {
  return _Tile(
    label: 'Reminders',
    value: '$count',
    subtitle: count == 0 ? 'No reminders' : 'Follow-ups set',
    icon: Icons.notifications_none_outlined,
    color: const Color(0xFF124DA3),
    destination: destination,
  );
}

class _LeaveStatistics extends StatelessWidget {
  const _LeaveStatistics({required this.leaves, required this.onOpen});

  final List<AdminLeave> leaves;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pending = leaves
        .where((leave) => leave.rawStatus == 'pending')
        .length;
    final approved = leaves
        .where((leave) => leave.rawStatus == 'approved')
        .toList();
    final rejected = leaves
        .where((leave) => leave.rawStatus == 'rejected')
        .length;
    final used = approved.fold<int>(0, (sum, leave) {
      final start = leave.start;
      if (start == null) return sum;
      return sum + inclusiveDays(start, leave.end ?? start);
    });
    final recent = [...leaves]
      ..sort((a, b) {
        final left = a.start ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.start ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
    final usedLabel = used == 1 ? '1 day used' : '$used days used';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConnectsGrid(
          children: [
            ConnectsStatCard(
              label: 'Total',
              value: '${leaves.length}',
              subtitle: leaves.length == 1 ? 'request' : 'requests',
              icon: Icons.event_note_outlined,
              color: colors.primary,
              onTap: onOpen,
            ),
            ConnectsStatCard(
              label: 'Pending',
              value: '$pending',
              subtitle: 'awaiting approval',
              icon: Icons.schedule_outlined,
              color: colors.warning,
              onTap: onOpen,
            ),
            ConnectsStatCard(
              label: 'Approved',
              value: '${approved.length}',
              subtitle: usedLabel,
              icon: Icons.check_circle_outline,
              color: colors.success,
              onTap: onOpen,
            ),
            ConnectsStatCard(
              label: 'Rejected',
              value: '$rejected',
              subtitle: rejected == 1 ? 'request' : 'requests',
              icon: Icons.cancel_outlined,
              color: colors.danger,
              onTap: onOpen,
            ),
          ],
        ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 10),
          ConnectsCard(
            onTap: onOpen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final leave in recent.take(3)) ...[
                  if (leave != recent.first)
                    Divider(height: 1, color: colors.border),
                  _RecentLeave(leave: leave),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _RecentLeave extends StatelessWidget {
  const _RecentLeave({required this.leave});

  final AdminLeave leave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final start = leave.start;
    final end = leave.end ?? start;
    final days = start == null ? 0 : inclusiveDays(start, end!);
    final tone = switch (leave.rawStatus) {
      'approved' => colors.success,
      'rejected' => colors.danger,
      _ => colors.warning,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leave.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                if (start != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${_leaveSpan(start, end!)}  ·  $days day(s)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConnectsStatusChip(label: leave.status, color: tone),
        ],
      ),
    );
  }
}

String _leaveSpan(DateTime start, DateTime end) {
  String day(DateTime date) => '${monthShort[date.month - 1]} ${date.day}';
  if (start.year == end.year &&
      start.month == end.month &&
      start.day == end.day) {
    return '${day(start)}, ${start.year}';
  }
  if (start.year == end.year) {
    return '${day(start)} – ${day(end)}, ${start.year}';
  }
  return '${day(start)}, ${start.year} – ${day(end)}, ${end.year}';
}
