import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Eswari Capital calls. The book loads in pages, then filters stay on the device.
class AdminCapitalCalls extends StatefulWidget {
  const AdminCapitalCalls({
    super.key,
    required this.calls,
    required this.total,
    this.people = const [],
    this.loadBook,
  });

  final List<CapitalCall> calls;
  final int total;
  final List<AdminPerson> people;
  final Future<List<CapitalCall>> Function(
    void Function(List<CapitalCall> loaded, int total) onPage,
  )?
  loadBook;

  @override
  State<AdminCapitalCalls> createState() => _AdminCapitalCallsState();
}

class _AdminCapitalCallsState extends State<AdminCapitalCalls> {
  final _search = TextEditingController();
  late List<CapitalCall> _book = widget.calls;
  int? _total;
  String _status = 'all';
  String _interest = 'all';
  String _assignee = 'all';
  String _conversion = 'all';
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
  void didUpdateWidget(covariant AdminCapitalCalls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.calls, widget.calls)) _book = widget.calls;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _interest != 'all' ||
      _assignee != 'all' ||
      _conversion != 'all';

  int _statusCount(String status) =>
      _book.where((call) => call.status == status).length;

  List<CapitalCall> get _visible {
    final query = _search.text.trim().toLowerCase();
    return _book.where((call) {
      final named =
          query.isEmpty ||
          call.name.toLowerCase().contains(query) ||
          call.phone.toLowerCase().contains(query) ||
          call.email.toLowerCase().contains(query) ||
          call.companyName.toLowerCase().contains(query);
      final status = _status == 'all' || call.status == _status;
      final interest = _interest == 'all' || call.interest == _interest;
      final assignee =
          _assignee == 'all' ||
          (_assignee == 'unassigned' && call.assignee.trim().isEmpty) ||
          call.assigneeId?.toString() == _assignee;
      final conversion =
          _conversion == 'all' ||
          (_conversion == 'converted' && call.converted) ||
          (_conversion == 'not_converted' && !call.converted);
      return named && status && interest && assignee && conversion;
    }).toList();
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

  String _filterLabel() {
    return [
      _statusName(_status),
      _interestName(_interest),
      _assigneeName(_assignee),
      _conversion == 'converted'
          ? 'Converted'
          : _conversion == 'not_converted'
          ? 'Not converted'
          : 'All calls',
    ].join(' · ');
  }

  String _assigneeName(String id) {
    if (id == 'all') return 'All assignees';
    if (id == 'unassigned') return 'Unassigned';
    for (final person in _assigneeChoices) {
      if (person.id == id) return person.name;
    }
    return 'Assignee';
  }

  void _toggleStatus(String status) {
    setState(() => _status = _status == status ? 'all' : status);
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
        interest: _interest,
        assignee: _assignee,
        conversion: _conversion,
        assignees: _assigneeChoices,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _interest = picked.interest;
      _assignee = picked.assignee;
      _conversion = picked.conversion;
    });
  }

  Future<void> _openCall(CapitalCall call) {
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
    final converted = _book.where((call) => call.converted).length;
    return AdminCreateFab(
      label: 'Add call',
      forManager: true,
      forStaff: true,
      onPressed: () => editCapitalCall(context),
      importLabel: 'Import calls',
      onImport: () => importCapitalCalls(context),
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
                    label: 'Total',
                    value: '$loaded',
                    note: loaded == total ? null : 'of $total',
                  ),
                  _Stat(
                    label: 'Converted',
                    value: '$converted',
                    valueColor: colors.success,
                    selected: _conversion == 'converted',
                    onTap: _toggleConverted,
                  ),
                  _Stat(
                    label: 'Pending',
                    value: '${_statusCount('pending')}',
                    valueColor: colors.caution,
                    selected: _status == 'pending',
                    onTap: () => _toggleStatus('pending'),
                  ),
                  _Stat(
                    label: 'Answered',
                    value: '${_statusCount('answered')}',
                    valueColor: colors.success,
                    selected: _status == 'answered',
                    onTap: () => _toggleStatus('answered'),
                  ),
                  _Stat(
                    label: 'Not Answered',
                    value: '${_statusCount('not_answered')}',
                    valueColor: colors.danger,
                    selected: _status == 'not_answered',
                    onTap: () => _toggleStatus('not_answered'),
                  ),
                  _Stat(
                    label: 'Not Interested',
                    value: '${_statusCount('not_interested')}',
                    selected: _status == 'not_interested',
                    onTap: () => _toggleStatus('not_interested'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConnectsSearchField(
                hint: 'Search by name or phone...',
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
                    onEdit: () => editCapitalCall(context, call),
                    // Calls stay on the live site. Admins cannot delete them.
                    // onDelete: () => deleteCapitalCall(context, call),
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
}

class _CallFilter {
  const _CallFilter({
    required this.status,
    required this.interest,
    required this.assignee,
    required this.conversion,
  });

  final String status;
  final String interest;
  final String assignee;
  final String conversion;
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.note,
    this.onTap,
    this.selected = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? note;
  final VoidCallback? onTap;
  final bool selected;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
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
          if (note != null)
            Text(
              note!,
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
        ],
      ),
    );
  }
}

class _CallCard extends StatelessWidget {
  const _CallCard({required this.call, required this.onTap, this.actions});

  final CapitalCall call;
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
                child: Text(
                  call.name.isEmpty ? 'Unnamed call' : call.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
          if (call.phone.isNotEmpty) ...[
            const SizedBox(height: 2),
            ConnectsPhone(
              call.phone,
              style: const TextStyle(fontSize: 13),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  call.interestLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              if (call.converted) ...[
                const SizedBox(width: 8),
                _Pill(label: 'Converted', tone: colors.success),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            call.assignee.trim().isEmpty
                ? 'Unassigned'
                : 'Assigned: ${call.assignee}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _CallDetail extends StatelessWidget {
  const _CallDetail({required this.call, required this.scrollController});

  final CapitalCall call;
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
                child: Text(
                  call.name.isEmpty ? 'Unnamed call' : call.name,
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
          if (call.phone.isNotEmpty)
            ConnectsPhone(
              call.phone,
              style: const TextStyle(fontSize: 14),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill(label: call.statusLabel, tone: tone),
              _Pill(label: call.interestLabel, tone: colors.primary),
              if (call.converted)
                _Pill(label: 'Converted', tone: colors.success),
            ],
          ),
          if (call.email.isNotEmpty) _Fact('Email', call.email),
          if (call.companyName.isNotEmpty) _Fact('Company', call.companyName),
          _Fact(
            'Assigned to',
            call.assignee.trim().isEmpty ? 'Unassigned' : call.assignee,
          ),
          if (call.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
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
            Text(call.notes, style: const TextStyle(fontSize: 14, height: 1.4)),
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
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.status,
    required this.interest,
    required this.assignee,
    required this.conversion,
    required this.assignees,
  });

  final String status;
  final String interest;
  final String assignee;
  final String conversion;
  final List<({String id, String name})> assignees;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _interest = widget.interest;
  late String _assignee = widget.assignee;
  late String _conversion = widget.conversion;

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
          interest: _interest,
          assignee: _assignee,
          conversion: _conversion,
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
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        ConnectsChoiceGroup(
          label: 'Interest',
          selected: _interest,
          options: const [
            FilterOption('All interests', 'all'),
            FilterOption('Not Decided', 'none'),
            FilterOption('Loan', 'loan'),
            FilterOption('GST Service', 'gst'),
            FilterOption('MSME Service', 'msme'),
            FilterOption('Income Tax Filing', 'itr'),
          ],
          onChanged: (value) => setState(() => _interest = value),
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
      }[status] ??
      'All status';
}

String _interestName(String interest) {
  return const {
        'all': 'All interests',
        'none': 'Not Decided',
        'loan': 'Loan',
        'gst': 'GST Service',
        'msme': 'MSME Service',
        'itr': 'Income Tax Filing',
      }[interest] ??
      'All interests';
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'answered' => colors.success,
    'not_answered' => colors.danger,
    'busy' => colors.warning,
    'pending' => colors.caution,
    _ => colors.textSecondary,
  };
}
