import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_record_forms.dart';

/// Live leave list, laid out like the website's management screen.
class AdminLeaves extends StatefulWidget {
  const AdminLeaves({super.key, required this.items, this.ownRequests = false});

  final List<AdminLeave> items;

  /// Staff and managers file and edit their own requests. They cannot decide them.
  final bool ownRequests;

  @override
  State<AdminLeaves> createState() => _AdminLeavesState();
}

class _AdminLeavesState extends State<AdminLeaves> {
  final _search = TextEditingController();
  late DateTime _from;
  late DateTime _to;
  String _employee = 'All Employees';
  String _status = 'All Status';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _from = DateTime(now.year, now.month);
    _to = DateTime(now.year, now.month + 1, 0);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters(List<String> employees) async {
    final picked =
        await showModalBottomSheet<
          ({String employee, String status, DateTime from, DateTime to})
        >(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withValues(alpha: 0.45),
          builder: (context) {
            return _FilterSheet(
              employee: _employee,
              status: _status,
              from: _from,
              to: _to,
              employees: employees,
            );
          },
        );
    if (picked == null || !mounted) return;
    setState(() {
      _employee = picked.employee;
      _status = picked.status;
      _from = picked.from;
      _to = picked.to;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final query = _search.text.trim().toLowerCase();
    final matched = widget.items.where((item) {
      final name = _employee == 'All Employees' || item.name == _employee;
      final status = _status == 'All Status' || item.status == _status;
      final text = query.isEmpty || item.name.toLowerCase().contains(query);
      return name && status && text;
    }).toList();
    final shown = matched.where((item) => _inRange(item, _from, _to)).toList();
    final employees = _names(widget.items.map((item) => item.name));
    final pending = matched
        .where((item) => item.status.toLowerCase() == 'pending')
        .length;
    final approved = matched
        .where((item) => item.status.toLowerCase() == 'approved')
        .length;
    final rejected = matched
        .where((item) => item.status.toLowerCase() == 'rejected')
        .length;
    final period = _periodLabel(_from, _to);
    final own = widget.ownRequests;
    return AdminCreateFab(
      label: own ? 'Apply leave' : 'Add leave',
      forApplicant: own,
      onPressed: () => editLeave(context, own: own),
      child: ConnectsPage(
        extraBottom: 72,
        children: [
        ConnectsSearchField(
          hint: 'Search by name...',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        ConnectsFilterBar(
          label:
              '$_employee · $_status · ${_periodLabel(_from, _to, compact: true)}',
          active:
              _employee != 'All Employees' ||
              _status != 'All Status' ||
              !_isFullMonth(_from, _to),
          onTap: () => _openFilters(employees),
        ),
        ConnectsCard(
          child: Row(
            children: [
              _Stat(
                label: 'Total',
                value: matched.length,
                color: colors.textPrimary,
              ),
              _Stat(label: 'Pending', value: pending, color: colors.warning),
              _Stat(label: 'Approved', value: approved, color: colors.success),
              _Stat(label: 'Rejected', value: rejected, color: colors.danger),
            ],
          ),
        ),
        // The selected range is already shown on the filter row.
        // ConnectsCard(
        //   padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        //   child: Row(
        //     children: [
        //       IconButton(
        //         tooltip: 'Previous month',
        //         onPressed: () => _movePeriod(-1),
        //         icon: const Icon(Icons.chevron_left),
        //       ),
        //       Expanded(
        //         child: Column(
        //           children: [
        //             Text(
        //               period,
        //               textAlign: TextAlign.center,
        //               style: const TextStyle(
        //                 fontSize: 15,
        //                 fontWeight: FontWeight.w700,
        //               ),
        //             ),
        //             Text(
        //               '$periodCount leave request${periodCount == 1 ? '' : 's'}',
        //               style: TextStyle(
        //                 fontSize: 12,
        //                 color: colors.textSecondary,
        //               ),
        //             ),
        //           ],
        //         ),
        //       ),
        //       IconButton(
        //         tooltip: 'Next month',
        //         onPressed: () => _movePeriod(1),
        //         icon: const Icon(Icons.chevron_right),
        //       ),
        //     ],
        //   ),
        // ),
        if (shown.isEmpty)
          ConnectsCard(
            child: Text(
              'No leave requests for $period',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final item in shown)
            _LeaveCard(
              item: item,
              actions: own
                  ? AdminWriteBar(
                      forApplicant: true,
                      onEdit: item.rawStatus == 'pending' && item.id != null
                          ? () => editLeave(context, item: item, own: true)
                          : null,
                    )
                  : AdminWriteBar(
                      // A leave is the staff or manager's request.
                      // Admins approve, reject, or delete it.
                      onApprove: item.rawStatus == 'pending' && item.id != null
                          ? () => approveLeave(context, item)
                          : null,
                      onReject: item.rawStatus == 'pending' && item.id != null
                          ? () => rejectLeave(context, item)
                          : null,
                      onDelete: item.id == null
                          ? null
                          : () => deleteLeave(context, item),
                    ),
            ),
        ],
      ),
    );
  }

  // void _movePeriod(int delta) {
  //   setState(() {
  //     if (_isFullMonth(_from, _to)) {
  //       final next = DateTime(_from.year, _from.month + delta);
  //       _from = DateTime(next.year, next.month);
  //       _to = DateTime(next.year, next.month + 1, 0);
  //       return;
  //     }
  //     final days = inclusiveDays(_from, _to);
  //     _from = dateOnly(_from).add(Duration(days: days * delta));
  //     _to = dateOnly(_to).add(Duration(days: days * delta));
  //   });
  // }
}

List<String> _names(Iterable<String> values) {
  final seen = <String>{};
  final names = <String>[];
  for (final value in values) {
    final name = value.trim();
    if (name.isEmpty || !seen.add(name.toLowerCase())) continue;
    names.add(name);
  }
  names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return names;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 0.3,
              fontWeight: FontWeight.w600,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.employee,
    required this.status,
    required this.from,
    required this.to,
    required this.employees,
  });

  final String employee;
  final String status;
  final DateTime from;
  final DateTime to;
  final List<String> employees;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _employee = widget.employee;
  late String _status = widget.status;
  late DateTime _from = widget.from;
  late DateTime _to = widget.to;

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(context, (
        employee: _employee,
        status: _status,
        from: _from,
        to: _to,
      )),
      children: [
        ConnectsSelectField(
          label: 'Employee',
          value: _employee,
          options: ['All Employees', ...widget.employees],
          onChanged: (value) => setState(() => _employee = value),
        ),
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All Status'),
            FilterOption('Pending'),
            FilterOption('Approved'),
            FilterOption('Rejected'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        const SizedBox(height: 12),
        _DateRangeField(
          from: _from,
          to: _to,
          onChanged: (from, to) => setState(() {
            _from = from;
            _to = to;
          }),
        ),
      ],
    );
  }
}

class _DateRangeField extends StatelessWidget {
  const _DateRangeField({
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final DateTime from;
  final DateTime to;
  final void Function(DateTime from, DateTime to) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date range',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Material(
          color: colors.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035, 12, 31),
                initialDateRange: DateTimeRange(start: from, end: to),
                currentDate: DateTime.now(),
                helpText: 'Select date range',
              );
              if (picked == null) return;
              onChanged(
                DateTime(
                  picked.start.year,
                  picked.start.month,
                  picked.start.day,
                ),
                DateTime(picked.end.year, picked.end.month, picked.end.day),
              );
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.date_range_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _periodLabel(from, to),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.item, this.actions});

  final AdminLeave item;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = _statusColor(item.status, colors);
    final start = item.start;
    final end = item.end ?? start;
    final days = start == null || end == null ? 0 : inclusiveDays(start, end);
    final rejected =
        item.status.toLowerCase() == 'rejected' &&
        item.rejectionReason.isNotEmpty;
    final hasDoc = item.documentUrl.isNotEmpty;
    return ConnectsCard(
      padding: EdgeInsets.zero,
      onTap: () => _openLeave(context, item),
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (item.status.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _StatusPill(label: item.status, color: color),
                    ],
                  ],
                ),
                if (item.role.isNotEmpty)
                  Text(
                    item.role,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                const SizedBox(height: 12),
                Text(
                  item.type,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (start != null && end != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _range(start, end),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$days day(s)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
                if (item.reason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    item.reason,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
                if (rejected) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Rejected: ${item.rejectionReason}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.danger),
                  ),
                ],
              ],
            ),
          ),
          if (hasDoc)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 16,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Doc',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens at 60% of the screen. Scrolling the reason grows it to 90%.
void _openLeave(BuildContext context, AdminLeave item) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return _LeaveDetail(item: item, scrollController: scrollController);
        },
      );
    },
  );
}

class _LeaveDetail extends StatelessWidget {
  const _LeaveDetail({required this.item, required this.scrollController});

  final AdminLeave item;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = _statusColor(item.status, colors);
    final start = item.start;
    final end = item.end ?? start;
    final days = start == null || end == null ? 0 : inclusiveDays(start, end);
    final rejected =
        item.status.toLowerCase() == 'rejected' &&
        item.rejectionReason.isNotEmpty;
    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
              if (item.status.isNotEmpty) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: _StatusPill(label: item.status, color: color),
                ),
              ],
              IconButton(
                tooltip: 'Close',
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          if (item.role.isNotEmpty)
            Text(
              item.role,
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          const SizedBox(height: 14),
          Text(
            item.type,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          if (start != null && end != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _range(start, end),
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ),
                Text(
                  '$days day(s)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Reason',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.raised,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                item.reason.isEmpty ? 'No reason given.' : item.reason,
                style: const TextStyle(fontSize: 14, height: 1.45),
              ),
            ),
          ),
          if (rejected) ...[
            const SizedBox(height: 12),
            Text(
              'Rejected: ${item.rejectionReason}',
              style: TextStyle(fontSize: 13, height: 1.4, color: colors.danger),
            ),
          ],
          if (item.documentUrl.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 16,
                  color: colors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Doc',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.soften(color),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _statusColor(String status, ConnectsColors colors) {
  switch (status.toLowerCase()) {
    case 'pending':
      return colors.warning;
    case 'approved':
      return colors.success;
    case 'rejected':
      return colors.danger;
    default:
      return colors.textMuted;
  }
}

String _range(DateTime start, DateTime end) {
  String day(DateTime value) =>
      '${monthShort[value.month - 1]} ${value.day.toString().padLeft(2, '0')}';
  return '${day(start)} – ${day(end)}, ${end.year}';
}

String _short(DateTime value) =>
    '${monthShort[value.month - 1]} ${value.day}, ${value.year}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _isFullMonth(DateTime from, DateTime to) {
  final start = DateTime(from.year, from.month);
  final end = DateTime(from.year, from.month + 1, 0);
  return _sameDay(from, start) && _sameDay(to, end);
}

bool _inRange(AdminLeave item, DateTime from, DateTime to) {
  final start = item.start;
  if (start == null) return false;
  final end = item.end ?? start;
  return !dateOnly(end).isBefore(dateOnly(from)) &&
      !dateOnly(start).isAfter(dateOnly(to));
}

String _periodLabel(DateTime from, DateTime to, {bool compact = false}) {
  if (_isFullMonth(from, to)) {
    final name = compact
        ? monthShort[from.month - 1]
        : monthNames[from.month - 1];
    return '$name ${from.year}';
  }
  if (_sameDay(from, to)) return _short(from);
  return '${monthShort[from.month - 1]} ${from.day} – ${monthShort[to.month - 1]} ${to.day}, ${to.year}';
}
