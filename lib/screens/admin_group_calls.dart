import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Eswari Group call book. The website keeps this list on the device and filters it there.
class AdminGroupCalls extends StatefulWidget {
  const AdminGroupCalls({
    super.key,
    required this.calls,
    required this.total,
    this.people = const [],
    this.loadBook,
  });

  final List<GroupCall> calls;
  final int total;
  final List<AdminPerson> people;
  final Future<List<GroupCall>> Function(
    void Function(List<GroupCall> loaded, int total) onPage,
  )? loadBook;

  @override
  State<AdminGroupCalls> createState() => _AdminGroupCallsState();
}

class _AdminGroupCallsState extends State<AdminGroupCalls> {
  final _search = TextEditingController();
  late List<GroupCall> _book = widget.calls;
  int? _total;
  String _status = 'all';
  String _conversion = 'all';
  String _assignee = 'all';
  DateTime? _day;
  var _loading = false;

  @override
  void initState() {
    super.initState();
    final load = widget.loadBook;
    if (load == null) return;
    _loading = true;
    load((book, total) {
          if (!mounted) return;
          setState(() {
            _book = book;
            _total = total;
          });
        })
        .then((book) {
          if (!mounted) return;
          setState(() {
            _book = book;
            _loading = false;
          });
        })
        .catchError((_) {
          if (mounted) setState(() => _loading = false);
        });
  }

  @override
  void didUpdateWidget(covariant AdminGroupCalls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.calls, widget.calls)) _book = widget.calls;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _conversion != 'all' ||
      _assignee != 'all' ||
      _day != null;

  int get _todayCount => _book.where((call) => call.calledOn(_today)).length;

  int get _answeredCount => _book
      .where((call) => call.calledOn(_today) && call.status == 'answered')
      .length;

  int get _convertedCount => _book.where((call) => call.converted).length;

  List<GroupCall> get _visible {
    final query = _search.text.trim().toLowerCase();
    return _book.where((call) {
      final named =
          query.isEmpty ||
          call.name.toLowerCase().contains(query) ||
          call.phone.toLowerCase().contains(query);
      final status = _status == 'all' || call.status == _status;
      final conversion =
          _conversion == 'all' ||
          (_conversion == 'converted' && call.converted) ||
          (_conversion == 'not_converted' && !call.converted);
      final assignee =
          _assignee == 'all' ||
          (_assignee == 'unassigned' && call.assignee.trim().isEmpty) ||
          call.assigneeId?.toString() == _assignee;
      final day = _day == null || call.calledOn(_day!);
      return named && status && conversion && assignee && day;
    }).toList();
  }

  String _filterLabel() {
    final parts = <String>[
      _statusName(_status),
      _conversion == 'converted'
          ? 'Converted'
          : _conversion == 'not_converted'
          ? 'Not converted'
          : 'All calls',
      _assigneeName(_assignee),
    ];
    final day = _day;
    if (day != null) parts.add(_sameDay(day, _today) ? 'Today' : _written(day));
    return parts.join(' · ');
  }

  String _assigneeName(String id) {
    if (id == 'all') return 'All assignees';
    if (id == 'unassigned') return 'Unassigned';
    for (final person in _assigneeChoices) {
      if (person.id == id) return person.name;
    }
    return 'Assignee';
  }

  List<({String id, String name})> get _assigneeChoices {
    final seen = <String>{};
    final choices = <({String id, String name})>[];
    for (final person in widget.people) {
      final id = person.recordId?.toString();
      if (id == null || person.name.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: person.name));
    }
    for (final call in _book) {
      final id = call.assigneeId?.toString();
      if (id == null || call.assignee.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: call.assignee));
    }
    choices.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return choices;
  }

  void _toggleToday() {
    final today = _today;
    setState(() => _day = _sameDay(_day, today) ? null : today);
  }

  void _toggleAnswered() {
    setState(() => _status = _status == 'answered' ? 'all' : 'answered');
  }

  void _toggleConverted() {
    setState(
      () => _conversion = _conversion == 'converted' ? 'all' : 'converted',
    );
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<_CallFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        status: _status,
        conversion: _conversion,
        assignee: _assignee,
        day: _day,
        assignees: _assigneeChoices,
        today: _today,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _conversion = picked.conversion;
      _assignee = picked.assignee;
      _day = picked.day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final calls = _visible;
    final loaded = _book.length;
    final total = _total ?? widget.total;
    final caption = _loading
        ? 'Loading $loaded of $total'
        : !_filtered && total > loaded
        ? 'Showing $loaded of $total'
        : calls.length == 1
        ? '1 call'
        : '${calls.length} calls';
    return AdminCreateFab(
      label: 'Add call',
      forManager: true,
      forStaff: true,
      onPressed: () => editGroupCall(context),
      importLabel: 'Import calls',
      onImport: () => importGroupCalls(context),
      child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ConnectsGrid(
                columns: 3,
                children: [
                  _Stat(
                    label: 'Today',
                    value: '$_todayCount',
                    selected: _sameDay(_day, _today),
                    onTap: _toggleToday,
                  ),
                  _Stat(
                    label: 'Answered',
                    value: '$_answeredCount',
                    valueColor: colors.success,
                    selected: _status == 'answered',
                    onTap: _toggleAnswered,
                  ),
                  _Stat(
                    label: 'Converted',
                    value: '$_convertedCount',
                    valueColor: colors.primary,
                    selected: _conversion == 'converted',
                    onTap: _toggleConverted,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConnectsSearchField(
                hint: 'Search by name or phone number...',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ConnectsFilterBar(
                label: _filterLabel(),
                active: _filtered && _search.text.trim().isEmpty,
                onTap: _openFilters,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Call List',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    caption,
                    style: TextStyle(fontSize: 13, color: colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
        if (calls.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Text(
                  _book.isEmpty ? 'No calls available' : 'No calls found',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index.isOdd) return const SizedBox(height: 8);
                final call = calls[index ~/ 2];
                return _CallCard(
                  call: call,
                  onTap: () => _openCall(call),
                  actions: AdminWriteBar(
                    forManager: true,
                    forStaff: true,
                    onEdit: () => editGroupCall(context, call),
                    convertLabel: 'Convert to lead',
                    onConvert: call.converted
                        ? null
                        : () => convertGroupCall(context, call),
                    // Calls stay on the live site. Admins cannot delete them.
                    // onDelete: () => deleteGroupCall(context, call),
                  ),
                );
              }, childCount: calls.length * 2 - 1),
            ),
          ),
        if (_loading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ),
      ],
      ),
    );
  }

  Future<void> _openCall(GroupCall call) {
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
            return _CallDetail(call: call, scrollController: scrollController);
          },
        );
      },
    );
  }
}

class _CallFilter {
  const _CallFilter({
    required this.status,
    required this.conversion,
    required this.assignee,
    required this.day,
  });

  final String status;
  final String conversion;
  final String assignee;
  final DateTime? day;
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.onTap,
    this.selected = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final bool selected;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      color: selected ? colors.primary.withValues(alpha: 0.08) : null,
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
              color: valueColor ?? colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CallCard extends StatelessWidget {
  const _CallCard({required this.call, required this.onTap, this.actions});

  final GroupCall call;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
                child: call.phone.isEmpty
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
              ),
              const SizedBox(width: 8),
              _Pill(label: call.statusLabel, tone: tone),
            ],
          ),
          if (call.name.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Name: ',
                    style: TextStyle(fontSize: 13, color: colors.textMuted),
                  ),
                  TextSpan(
                    text: call.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (call.converted) ...[
            const SizedBox(height: 6),
            _Pill(label: 'Lead', tone: colors.primary),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  call.assignee.trim().isEmpty
                      ? 'Unassigned'
                      : 'Assigned ${call.assignee}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _lastCall(call.calledAt),
                style: TextStyle(fontSize: 12, color: colors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CallDetail extends StatelessWidget {
  const _CallDetail({required this.call, required this.scrollController});

  final GroupCall call;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(call.status, colors);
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
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: call.phone.isEmpty
                    ? const Text(
                        'No phone',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : ConnectsPhone(
                        call.phone,
                        style: const TextStyle(
                          fontSize: 18,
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
          if (call.name.isNotEmpty)
            Text(
              call.name,
              style: TextStyle(fontSize: 14, color: colors.textSecondary),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill(label: call.statusLabel, tone: tone),
              if (call.converted) _Pill(label: 'Lead', tone: colors.primary),
            ],
          ),
          const SizedBox(height: 8),
          _Fact(
            'Assigned to',
            call.assignee.trim().isEmpty ? 'Unassigned' : call.assignee,
          ),
          _Fact('Last call', _lastCall(call.calledAt)),
          if (call.createdAt != null)
            _Fact('Created', _written(call.createdAt!)),
          if (call.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'NOTES',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              call.notes,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: colors.textMuted)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: tone),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.status,
    required this.conversion,
    required this.assignee,
    required this.day,
    required this.assignees,
    required this.today,
  });

  final String status;
  final String conversion;
  final String assignee;
  final DateTime? day;
  final List<({String id, String name})> assignees;
  final DateTime today;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _conversion = widget.conversion;
  late String _assignee = widget.assignee;
  late DateTime? _day = widget.day;

  @override
  Widget build(BuildContext context) {
    final selectedName = _assignee == 'all'
        ? 'All assignees'
        : _assignee == 'unassigned'
        ? 'Unassigned'
        : widget.assignees
              .where((person) => person.id == _assignee)
              .map((person) => person.name)
              .firstOrNull ??
            'Assignee';
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(
        context,
        _CallFilter(
          status: _status,
          conversion: _conversion,
          assignee: _assignee,
          day: _day,
        ),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('Pending', 'pending'),
            FilterOption('Answered', 'answered'),
            FilterOption('Not Answered', 'not_answered'),
            FilterOption('Busy', 'busy'),
            FilterOption('Not Interested', 'not_interested'),
            FilterOption('Custom', 'custom'),
          ],
          onChanged: (value) => setState(() => _status = value),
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
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Assignee',
            value: selectedName,
            options: [
              'All assignees',
              'Unassigned',
              for (final person in widget.assignees) person.name,
            ],
            onChanged: (value) {
              setState(() {
                if (value == 'All assignees') {
                  _assignee = 'all';
                } else if (value == 'Unassigned') {
                  _assignee = 'unassigned';
                } else {
                  _assignee = widget.assignees
                      .firstWhere((person) => person.name == value)
                      .id;
                }
              });
            },
          ),
        ),
        ConnectsChoiceGroup(
          label: 'Call date',
          selected: _day == null
              ? 'all'
              : _sameDay(_day, widget.today)
              ? 'today'
              : 'picked',
          options: const [
            FilterOption('All dates', 'all'),
            FilterOption('Today', 'today'),
          ],
          onChanged: (value) {
            setState(() {
              _day = value == 'today' ? widget.today : null;
            });
          },
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsDateField(
            label: 'Specific day',
            value: _day != null && !_sameDay(_day, widget.today) ? _day : null,
            placeholder: 'Any day',
            onChanged: (value) => setState(() => _day = value),
          ),
        ),
      ],
    );
  }
}

String _statusName(String status) {
  return const {
        'all': 'All status',
        'pending': 'Pending',
        'answered': 'Answered',
        'not_answered': 'Not Answered',
        'busy': 'Busy',
        'not_interested': 'Not Interested',
        'custom': 'Custom',
      }[status] ??
      'All status';
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'answered' => colors.success,
    'not_answered' => colors.danger,
    'busy' => colors.warning,
    'pending' => colors.caution,
    'custom' => colors.accent,
    _ => colors.textSecondary,
  };
}

String _lastCall(DateTime? value) {
  if (value == null) return 'Never';
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${monthShort[local.month - 1]} $day, $hour:$minute';
}

String _written(DateTime value) {
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  return '${monthShort[local.month - 1]} $day, ${local.year}';
}

bool _sameDay(DateTime? value, DateTime? day) {
  if (value == null || day == null) return false;
  return value.year == day.year &&
      value.month == day.month &&
      value.day == day.day;
}
