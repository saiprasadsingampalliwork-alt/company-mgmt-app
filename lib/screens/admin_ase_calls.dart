import 'dart:async';

import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// ASE Technologies call book. The next page loads when the list reaches the bottom.
class AdminAseCalls extends StatefulWidget {
  const AdminAseCalls({
    super.key,
    required this.calls,
    required this.total,
    required this.answered,
    required this.followUps,
    this.people = const [],
    this.loadPage,
    this.loadAnswered,
    this.loadFollowUps,
    this.loadDetail,
  });

  final List<AseCall> calls;
  final int total;
  final int answered;
  final int followUps;
  final List<AdminPerson> people;
  final Future<AseCallPage> Function(AseCallQuery query)? loadPage;
  final Future<int> Function(AseCallQuery query)? loadAnswered;
  final Future<int> Function(DateTime? day)? loadFollowUps;
  final Future<AseCallDetail> Function(int id)? loadDetail;

  @override
  State<AdminAseCalls> createState() => _AdminAseCallsState();
}

class _AdminAseCallsState extends State<AdminAseCalls> {
  final _search = TextEditingController();
  Timer? _searchTimer;
  late List<AseCall> _calls = widget.calls;
  late int _total = widget.total;
  AseCallQuery _query = const AseCallQuery();
  int _page = 1;
  late int _followUps = widget.followUps;
  int? _answered;
  bool _loading = false;
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();
    _hasMore = widget.calls.length < widget.total;
  }

  @override
  void didUpdateWidget(covariant AdminAseCalls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.calls, widget.calls)) return;
    _calls = widget.calls;
    _total = widget.total;
    _page = 1;
    _hasMore = widget.calls.length < widget.total;
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  int get _answeredShown {
    if (_query.status != 'all' && _query.status != 'answered') return 0;
    return _answered ?? widget.answered;
  }

  String _filterLabel() {
    const statuses = {
      'all': 'All status',
      'pending': 'Pending',
      'answered': 'Answered',
      'not_answered': 'Not Answered',
      'busy': 'Busy',
      'not_interested': 'Not Interested',
      'custom': 'Custom',
    };
    final parts = <String>[
      statuses[_query.status] ?? 'All status',
      _assigneeName(_query.assignee),
    ];
    if (_query.conversion == 'converted') parts.add('Converted');
    if (_query.conversion == 'not_converted') parts.add('Not converted');
    if (_query.overdue) parts.add('Overdue');
    final range = _rangeName(_query.from, _query.to);
    if (range != null) parts.add(range);
    if (_query.followUp != null) parts.add('Follow-ups');
    return parts.join(' · ');
  }

  String _assigneeName(String assignee) {
    if (assignee == 'all') return 'All assignees';
    if (assignee == 'unassigned') return 'Unassigned';
    for (final person in widget.people) {
      if (person.recordId?.toString() == assignee && person.name.isNotEmpty) {
        return person.name;
      }
    }
    return 'Assignee';
  }

  int get _filterCount {
    var count = 0;
    if (_query.status != 'all') count += 1;
    if (_query.assignee != 'all') count += 1;
    if (_query.conversion != 'all') count += 1;
    if (_query.overdue) count += 1;
    if (_query.from != null || _query.to != null) count += 1;
    if (_query.followUp != null) count += 1;
    return count;
  }

  Future<void> _apply(AseCallQuery query) async {
    final next = query.copyWith(page: 1, search: _search.text);
    setState(() => _query = next);
    final load = widget.loadPage;
    if (load == null) {
      final matched = widget.calls
          .where((call) => _matches(call, next))
          .toList();
      setState(() {
        _calls = matched;
        _total = matched.length;
        _hasMore = false;
        _answered = next.status == 'answered' ? matched.length : null;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final page = await load(next);
      int? answered;
      if (next.status != 'all' && next.status != 'answered') {
        answered = 0;
      } else if (next.status == 'answered') {
        answered = page.total;
      } else if (!next.isOpen) {
        answered = await widget.loadAnswered?.call(next);
      }
      if (!mounted) return;
      setState(() {
        _calls = page.calls;
        _total = page.total;
        _page = 1;
        _hasMore = page.calls.length < page.total;
        _answered = answered;
        _loading = false;
      });
      await _syncFollowUps(next);
    } catch (_) {
      if (!mounted) return;
      final matched = widget.calls
          .where((call) => _matches(call, next))
          .toList();
      setState(() {
        _calls = matched;
        _total = matched.length;
        _hasMore = false;
        _loading = false;
      });
    }
  }

  Future<void> _syncFollowUps(AseCallQuery query) async {
    final load = widget.loadFollowUps;
    if (load == null) return;
    final singleDay =
        query.from != null &&
        query.to != null &&
        _sameDay(query.from, query.to);
    final day = query.followUp ?? (singleDay ? query.from : null);
    if (day == null && (query.from != null || query.to != null)) return;
    try {
      final count = await load(day);
      if (mounted) setState(() => _followUps = count);
    } catch (_) {
      if (day == null && mounted) setState(() => _followUps = widget.followUps);
    }
  }

  Future<void> _loadMore() async {
    final load = widget.loadPage;
    if (load == null || _loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final page = await load(_query.copyWith(page: _page + 1));
      if (!mounted) return;
      final seen = _calls.map((call) => call.id).toSet();
      setState(() {
        _calls = [
          ..._calls,
          for (final call in page.calls)
            if (seen.add(call.id)) call,
        ];
        _total = page.total;
        _page += 1;
        _hasMore = page.calls.isNotEmpty && _calls.length < page.total;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<AseCallQuery>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(query: _query, people: widget.people),
    );
    if (picked == null || !mounted) return;
    await _apply(picked);
  }

  void _followUpsToday() {
    final today = _utcToday();
    final selected = _sameDay(_query.followUp, today);
    _search.clear();
    _apply(selected ? const AseCallQuery() : AseCallQuery(followUp: today));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = _filterCount > 0;
    return AdminCreateFab(
      label: 'Add call',
      forManager: true,
      forStaff: true,
      onPressed: () => editAseCall(context),
      importLabel: 'Import calls',
      onImport: () => importAseCalls(context),
      child: NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis != Axis.vertical) return false;
        if (notification is! ScrollUpdateNotification &&
            notification is! ScrollEndNotification) {
          return false;
        }
        final metrics = notification.metrics;
        if (metrics.maxScrollExtent > 0 && metrics.extentAfter < 480) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _loadMore();
          });
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          ConnectsGrid(
            columns: 3,
            children: [
              _Stat(
                label: 'Calls',
                value: '$_total',
                valueColor: colors.textPrimary,
              ),
              _Stat(
                label: 'Answered',
                value: '$_answeredShown',
                valueColor: colors.success,
              ),
              _Stat(
                label: 'Follow-ups',
                value: '$_followUps',
                valueColor: _followUps > 0
                    ? colors.warning
                    : colors.textPrimary,
                selected: _query.followUp != null,
                onTap: _followUpsToday,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConnectsSearchField(
            hint: 'Search calls by name or phone number...',
            controller: _search,
            onChanged: (_) {
              _searchTimer?.cancel();
              _searchTimer = Timer(
                const Duration(milliseconds: 300),
                () => _apply(_query),
              );
            },
          ),
          const SizedBox(height: 8),
          ConnectsFilterBar(
            label: _filterLabel(),
            active: active,
            onTap: _openFilters,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Call List',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                _total == 1 ? '1 call' : '$_total calls',
                style: TextStyle(fontSize: 13, color: colors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_calls.isEmpty)
            ConnectsCard(
              child: Text(
                'No calls found',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
            )
          else
            for (final call in _calls) ...[
              _CallCard(
                call: call,
                onTap: () => _openCall(call),
                actions: AdminWriteBar(
                  forManager: true,
                  forStaff: true,
                  onEdit: () => editAseCall(context, call),
                  // Calls stay on the live site. Admins cannot delete them.
                  // onDelete: () => deleteAseCall(context, call),
                ),
              ),
              const SizedBox(height: 8),
            ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }

  Future<void> _openCall(AseCall call) {
    return showModalBottomSheet<void>(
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
            return _CallDetail(
              call: call,
              scrollController: scrollController,
              loadDetail: widget.loadDetail,
            );
          },
        );
      },
    );
  }
}

bool _matches(AseCall call, AseCallQuery query) {
  final text = query.search.trim().toLowerCase();
  final named =
      text.isEmpty ||
      call.name.toLowerCase().contains(text) ||
      call.phone.toLowerCase().contains(text);
  final status = query.status == 'all' || call.status == query.status;
  final assignee =
      query.assignee == 'all' ||
      (query.assignee == 'unassigned' && call.assignee.trim().isEmpty) ||
      call.assigneeId?.toString() == query.assignee;
  final conversion =
      query.conversion == 'all' ||
      (query.conversion == 'converted' && call.converted) ||
      (query.conversion == 'not_converted' && !call.converted);
  final overdue = !query.overdue || call.overdueAt(DateTime.now());
  final created = call.createdAt?.toLocal();
  final from =
      query.from == null ||
      (created != null && !_beforeDay(created, query.from!));
  final to =
      query.to == null || (created != null && !_beforeDay(query.to!, created));
  final followUp =
      query.followUp == null || _sameDay(call.scheduledAt, query.followUp);
  return named &&
      status &&
      assignee &&
      conversion &&
      overdue &&
      from &&
      to &&
      followUp;
}

bool _beforeDay(DateTime value, DateTime day) {
  final left = DateTime(value.year, value.month, value.day);
  final right = DateTime(day.year, day.month, day.day);
  return left.isBefore(right);
}

bool _sameDay(DateTime? value, DateTime? day) {
  if (value == null || day == null) return false;
  final local = value.toLocal();
  return local.year == day.year &&
      local.month == day.month &&
      local.day == day.day;
}

DateTime _utcToday() {
  final now = DateTime.now().toUtc();
  return DateTime.utc(now.year, now.month, now.day);
}

String? _rangeName(DateTime? from, DateTime? to) {
  if (from == null && to == null) return null;
  final today = _utcToday();
  if (_sameDay(from, today) && _sameDay(to, today)) return 'Today';
  final weekStart = today.subtract(Duration(days: today.weekday - 1));
  if (_sameDay(from, weekStart) && _sameDay(to, today)) return 'This week';
  final monthStart = DateTime.utc(today.year, today.month, 1);
  if (_sameDay(from, monthStart) && _sameDay(to, today)) return 'This month';
  return _dateSpan(from, to);
}

String _dateSpan(DateTime? from, DateTime? to) {
  if (from == null && to == null) return 'All dates';
  String one(DateTime value) {
    final local = value.toLocal();
    return '${monthShort[local.month - 1]} ${local.day}';
  }

  if (from != null && to != null && !_sameDay(from, to)) {
    return '${one(from)} – ${one(to)}';
  }
  return one(from ?? to!);
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.valueColor,
    this.onTap,
    this.selected = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      color: selected ? colors.warning.withValues(alpha: 0.08) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 0.2,
              fontWeight: FontWeight.w600,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CallCard extends StatelessWidget {
  const _CallCard({required this.call, required this.onTap, this.actions});

  final AseCall call;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final services = call.services.take(3).toList();
    final extra = call.services.length - services.length;
    final tone = _statusTone(call.status, colors);
    return ConnectsCard(
      onTap: onTap,
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    call.phone.isEmpty
                        ? const Text(
                            'No phone',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : ConnectsPhone(
                            call.phone,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                    if (call.name.isNotEmpty)
                      Text(
                        call.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(label: call.statusLabel, tone: tone),
            ],
          ),
          if (call.converted || call.overdueAt(DateTime.now())) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                if (call.overdueAt(DateTime.now()))
                  Text(
                    'Overdue',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.danger,
                    ),
                  ),
                if (call.converted)
                  Text(
                    'Converted',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
              ],
            ),
          ],
          if (services.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final service in services) _ServiceChip(label: service),
                if (extra > 0)
                  Text(
                    '+$extra more',
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Assigned ',
                        style: TextStyle(fontSize: 12, color: colors.textMuted),
                      ),
                      TextSpan(
                        text: call.assigneeShort,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (call.createdAt != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 12,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  _cardWhen(call.createdAt!),
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: tone,
        ),
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1D4ED8),
        ),
      ),
    );
  }
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'answered' => colors.success,
    'not_answered' => colors.danger,
    'busy' => colors.warning,
    'pending' => colors.caution,
    'custom' => const Color(0xFF7C3AED),
    _ => colors.textSecondary,
  };
}

String _cardWhen(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour >= 12 ? 'PM' : 'AM';
  return '${monthShort[local.month - 1]} ${local.day}, ${hour.toString().padLeft(2, '0')}:$minute $suffix';
}

String _historyWhen(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour >= 12 ? 'pm' : 'am';
  final day = local.day.toString().padLeft(2, '0');
  return '$day ${monthShort[local.month - 1]} ${local.year}, ${hour.toString().padLeft(2, '0')}:$minute $suffix';
}

class _CallDetail extends StatefulWidget {
  const _CallDetail({
    required this.call,
    required this.scrollController,
    required this.loadDetail,
  });

  final AseCall call;
  final ScrollController scrollController;
  final Future<AseCallDetail> Function(int id)? loadDetail;

  @override
  State<_CallDetail> createState() => _CallDetailState();
}

class _CallDetailState extends State<_CallDetail> {
  var _tab = 'calls';
  var _loading = false;
  List<AseCallLog> _logs = const [];
  List<AseNote> _notes = const [];

  @override
  void initState() {
    super.initState();
    final load = widget.loadDetail;
    if (load == null) return;
    _loading = true;
    load(widget.call.id)
        .then((detail) {
          if (!mounted) return;
          setState(() {
            _logs = detail.logs;
            _notes = detail.notes;
            _loading = false;
          });
        })
        .catchError((_) {
          if (mounted) setState(() => _loading = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final call = widget.call;
    final title = call.name.isEmpty ? call.phone : call.name;
    final status = call.status == 'custom' && call.customStatus.isNotEmpty
        ? call.customStatus
        : call.status.isEmpty
        ? 'Unknown'
        : '${call.status[0].toUpperCase()}${call.status.substring(1)}';
    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Row(
            children: [
              Icon(Icons.phone_outlined, size: 16, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title.isEmpty ? 'Call' : title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Line(
            'Phone',
            call.phone.isEmpty ? 'Not provided' : call.phone,
            dial: call.phone.isNotEmpty,
          ),
          if (call.email.isNotEmpty) _Line('Email', call.email),
          _Line(
            'Assigned',
            call.assignee.trim().isEmpty ? 'Unassigned' : call.assignee,
          ),
          _Line('Status', status),
          const SizedBox(height: 12),
          Row(
            children: [
              _Tab(
                label: 'Call Log',
                selected: _tab == 'calls',
                onTap: () => setState(() => _tab = 'calls'),
              ),
              _Tab(
                label: 'Notes',
                selected: _tab == 'notes',
                onTap: () => setState(() => _tab = 'notes'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  _tab == 'calls' ? 'Loading history...' : 'Loading notes...',
                  style: TextStyle(fontSize: 13, color: colors.textMuted),
                ),
              ),
            )
          else if (_tab == 'calls')
            _History(logs: _logs)
          else
            _Notes(call: call, notes: _notes),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.dial = false});

  final String label;
  final String value;
  final bool dial;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final valueStyle = const TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
    if (!dial) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$label: ',
                style: TextStyle(fontSize: 13, color: colors.textMuted),
              ),
              TextSpan(text: value, style: valueStyle),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontSize: 13, color: colors.textMuted),
          ),
          Expanded(child: ConnectsPhone(value, style: valueStyle, maxLines: 2)),
        ],
      ),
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
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? colors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? colors.primary : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.logs});

  final List<AseCallLog> logs;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (logs.isEmpty) {
      return Text(
        'No call history yet. Status changes are logged automatically.',
        style: TextStyle(fontSize: 13, color: colors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.phone_outlined, size: 16, color: colors.primary),
            const SizedBox(width: 6),
            const Text(
              'Call History',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 6),
            Text(
              '(${logs.length})',
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final log in logs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: _statusTone(log.status, colors),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.phone, size: 12, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusPill(
                            label: log.statusLabel,
                            tone: _statusTone(log.status, colors),
                          ),
                          if (log.by.isNotEmpty)
                            Text(
                              log.by,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      if (log.at != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _historyWhen(log.at!),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                      if (log.notes.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            log.notes,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.call, required this.notes});

  final AseCall call;
  final List<AseNote> notes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final main = call.notes.trim();
    if (main.isEmpty && notes.isEmpty) {
      return Text(
        'No notes yet.',
        style: TextStyle(fontSize: 13, color: colors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (main.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Main Notes',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 4),
                Text(main, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        for (final note in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    note.author,
                    if (note.at != null) _historyWhen(note.at!),
                  ].where((part) => part.isNotEmpty).join(' · '),
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
                const SizedBox(height: 2),
                Text(note.content, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
      ],
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.query, required this.people});

  final AseCallQuery query;
  final List<AdminPerson> people;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.query.status;
  late String _assignee = widget.query.assignee;
  late String _conversion = widget.query.conversion;
  late bool _overdue = widget.query.overdue;
  late DateTime? _from = widget.query.from;
  late DateTime? _to = widget.query.to;
  late bool _followUps = widget.query.followUp != null;

  @override
  Widget build(BuildContext context) {
    final people = _assignees(widget.people);
    final assigneeLabel = people.entries
        .where((entry) => entry.value == _assignee)
        .map((entry) => entry.key)
        .firstOrNull;
    return ConnectsFilterSheet(
      onApply: () {
        final today = _utcToday();
        Navigator.pop(
          context,
          AseCallQuery(
            status: _status,
            assignee: _assignee,
            conversion: _conversion,
            overdue: _overdue,
            from: _from,
            to: _to,
            followUp: _followUps ? today : null,
          ),
        );
      },
      children: [
        ConnectsChoiceGroup(
          label: 'Call status',
          selected: _status,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('Pending', 'pending'),
            FilterOption('Answered', 'answered'),
            FilterOption('Not Answered', 'not_answered'),
            FilterOption('Busy', 'busy'),
            FilterOption('Not Interested', 'not_interested'),
            FilterOption('Custom', 'custom'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        const SizedBox(height: 8),
        ConnectsSelectField(
          label: 'Assignee',
          value: assigneeLabel ?? 'All assignees',
          options: people.keys.toList(),
          onChanged: (value) =>
              setState(() => _assignee = people[value] ?? 'all'),
        ),
        ConnectsChoiceGroup(
          label: 'Conversion',
          selected: _conversion,
          options: const [
            FilterOption('All calls', 'all'),
            FilterOption('Converted', 'converted'),
            FilterOption('Not converted', 'not_converted'),
          ],
          onChanged: (value) => setState(() => _conversion = value),
        ),
        _DateFilter(
          from: _from,
          to: _to,
          onChanged: (from, to) => setState(() {
            _from = from;
            _to = to;
          }),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ConnectsFilterChip(
                label: 'Overdue',
                selected: _overdue,
                onTap: () => setState(() => _overdue = !_overdue),
              ),
              ConnectsFilterChip(
                label: 'Follow-ups',
                selected: _followUps,
                onTap: () => setState(() => _followUps = !_followUps),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateFilter extends StatelessWidget {
  const _DateFilter({
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime? from, DateTime? to) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final chosen = from != null || to != null;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Date',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: chosen ? colors.primary : colors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final now = DateTime.now();
                final start = from?.toLocal() ?? now;
                final end = to?.toLocal() ?? start;
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035, 12, 31),
                  initialDateRange: DateTimeRange(
                    start: DateTime(start.year, start.month, start.day),
                    end: DateTime(end.year, end.month, end.day),
                  ),
                  currentDate: now,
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
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.date_range_outlined,
                        size: 18,
                        color: chosen ? colors.primary : colors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          chosen ? _dateSpan(from, to) : 'All dates',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      if (chosen)
                        IconButton(
                          tooltip: 'Clear date',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onChanged(null, null),
                          icon: Icon(
                            Icons.close,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                        )
                      else
                        const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Map<String, String> _assignees(List<AdminPerson> people) {
  final labels = <String, String>{
    'All assignees': 'all',
    'Unassigned': 'unassigned',
  };
  for (final person in people) {
    final id = person.recordId;
    if (id == null || person.name.trim().isEmpty) continue;
    var label = person.name.trim();
    if (labels.containsKey(label)) {
      label = person.username.isEmpty
          ? '$label $id'
          : '$label · ${person.username}';
    }
    labels[label] = '$id';
  }
  return labels;
}
