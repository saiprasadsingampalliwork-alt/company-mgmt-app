import 'dart:async';

import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_record_forms.dart';

/// ASE Technologies tasks converted from leads. Read only.
class AdminAseTasks extends StatefulWidget {
  const AdminAseTasks({super.key, required this.tasks, required this.total});

  final List<AseTask> tasks;
  final int total;

  @override
  State<AdminAseTasks> createState() => _AdminAseTasksState();
}

class _AdminAseTasksState extends State<AdminAseTasks> {
  final _search = TextEditingController();
  Timer? _searchTimer;
  _TaskQuery _query = const _TaskQuery();

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  List<AseTask> _matched({bool ignoreStatus = false}) {
    return [
      for (final task in widget.tasks)
        if (_matches(task, _query, ignoreStatus: ignoreStatus)) task,
    ];
  }

  int _statusCount(String status) {
    return _matched(ignoreStatus: true)
        .where((task) => task.status == status)
        .length;
  }

  int get _shown {
    final matched = _matched().length;
    if (_query.isOpen && widget.total > widget.tasks.length)
      return widget.total;
    return matched;
  }

  String _filterLabel() {
    const statuses = {
      'all': 'All status',
      'pending': 'Pending',
      'in_progress': 'In Progress',
      'completed': 'Completed',
      'cancelled': 'Cancelled',
    };
    const priorities = {
      'all': 'All priority',
      'low': 'Low',
      'medium': 'Medium',
      'high': 'High',
      'urgent': 'Urgent',
    };
    const types = {
      'all': 'All types',
      'call': 'Call',
      'email': 'Email',
      'meeting': 'Meeting',
      'research': 'Research',
      'proposal': 'Proposal',
      'followup': 'Follow Up',
      'other': 'Other',
    };
    final parts = <String>[
      statuses[_query.status] ?? 'All status',
      priorities[_query.priority] ?? 'All priority',
      types[_query.type] ?? 'All types',
    ];
    if (_query.assignee != 'all') parts.add(_assigneeName(_query.assignee));
    final range = _rangeName(_query.from, _query.to);
    if (range != null) parts.add(range);
    return parts.join(' · ');
  }

  String _assigneeName(String id) {
    for (final task in widget.tasks) {
      if ('${task.assigneeId}' == id && task.assignee.isNotEmpty) {
        return task.shortAssignee;
      }
    }
    return 'Assignee';
  }

  bool get _filtersOn =>
      _query.status != 'all' ||
      _query.priority != 'all' ||
      _query.type != 'all' ||
      _query.assignee != 'all' ||
      _query.from != null ||
      _query.to != null;

  void _selectStatus(String status) {
    setState(() {
      if (status == 'all' || _query.status == status) {
        _query = _query.copyWith(status: 'all');
      } else {
        _query = _query.copyWith(status: status);
      }
    });
  }

  Future<void> _openFilters() async {
    final next = await showModalBottomSheet<_TaskQuery>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(query: _query, tasks: widget.tasks),
    );
    if (next == null || !mounted) return;
    setState(() => _query = next.copyWith(search: _search.text));
  }

  void _openTask(AseTask task) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _TaskDetail(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tasks = _matched();
    final shown = _shown;
    final admin = adminCanWrite(context);
    return AdminCreateFab(
      label: 'Add task',
      forManager: true,
      onPressed: () => editAseTask(context),
      child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'Total',
                value: '$shown',
                valueColor: colors.primary,
                onTap: () => _selectStatus('all'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _Stat(
                label: 'Pending',
                value: '${_statusCount('pending')}',
                valueColor: colors.warning,
                selected: _query.status == 'pending',
                onTap: () => _selectStatus('pending'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _Stat(
                label: 'Progress',
                value: '${_statusCount('in_progress')}',
                valueColor: colors.primary,
                selected: _query.status == 'in_progress',
                onTap: () => _selectStatus('in_progress'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _Stat(
                label: 'Done',
                value: '${_statusCount('completed')}',
                valueColor: colors.success,
                selected: _query.status == 'completed',
                onTap: () => _selectStatus('completed'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ConnectsSearchField(
          hint: 'Search tasks by title, company, contact...',
          controller: _search,
          onChanged: (_) {
            _searchTimer?.cancel();
            _searchTimer = Timer(const Duration(milliseconds: 300), () {
              if (!mounted) return;
              setState(() => _query = _query.copyWith(search: _search.text));
            });
          },
        ),
        const SizedBox(height: 8),
        ConnectsFilterBar(
          label: _filterLabel(),
          active: _filtersOn,
          onTap: _openFilters,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Task List',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              shown == 1 ? '1 task' : '$shown tasks',
              style: TextStyle(fontSize: 13, color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          const ConnectsCard(
            child: Center(
              child: Text(
                'No tasks found',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          )
        else
          for (final task in tasks) ...[
            _TaskCard(
              task: task,
              onTap: () => _openTask(task),
              actions: AdminWriteBar(
                forManager: true,
                onEdit: () => editAseTask(context, task),
                onDelete: admin ? () => deleteAseTask(context, task) : null,
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
      ),
    );
  }
}

class _TaskQuery {
  const _TaskQuery({
    this.search = '',
    this.status = 'all',
    this.priority = 'all',
    this.type = 'all',
    this.assignee = 'all',
    this.from,
    this.to,
  });

  final String search;
  final String status;
  final String priority;
  final String type;
  final String assignee;
  final DateTime? from;
  final DateTime? to;

  bool get isOpen =>
      search.trim().isEmpty &&
      status == 'all' &&
      priority == 'all' &&
      type == 'all' &&
      assignee == 'all' &&
      from == null &&
      to == null;

  _TaskQuery copyWith({
    String? search,
    String? status,
    String? priority,
    String? type,
    String? assignee,
    DateTime? from,
    DateTime? to,
    bool clearFrom = false,
    bool clearTo = false,
  }) {
    return _TaskQuery(
      search: search ?? this.search,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      type: type ?? this.type,
      assignee: assignee ?? this.assignee,
      from: clearFrom ? null : from ?? this.from,
      to: clearTo ? null : to ?? this.to,
    );
  }
}

bool _matches(AseTask task, _TaskQuery query, {bool ignoreStatus = false}) {
  final search = query.search.trim().toLowerCase();
  if (search.isNotEmpty) {
    final haystack = [
      task.title,
      task.company,
      task.contact,
      task.phone,
      task.assignee,
    ].join(' ').toLowerCase();
    if (!haystack.contains(search)) return false;
  }
  if (!ignoreStatus && query.status != 'all' && task.status != query.status) {
    return false;
  }
  if (query.priority != 'all' && task.priority != query.priority) return false;
  if (query.type != 'all' && task.type != query.type) return false;
  if (query.assignee != 'all' && '${task.assigneeId}' != query.assignee) {
    return false;
  }
  return _inRange(task.due, query.from, query.to);
}

bool _inRange(DateTime? due, DateTime? from, DateTime? to) {
  if (from == null && to == null) return true;
  if (due == null) return false;
  final local = due.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  if (from != null && day.isBefore(DateTime(from.year, from.month, from.day))) {
    return false;
  }
  if (to != null && day.isAfter(DateTime(to.year, to.month, to.day))) {
    return false;
  }
  return true;
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      color: selected ? colors.primary.withValues(alpha: 0.08) : null,
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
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
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap, this.actions});

  final AseTask task;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(task.status, colors);
    return ConnectsCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      actions: actions,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: tone),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title.isEmpty ? 'Task' : task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (task.company.isNotEmpty)
                              Text(
                                task.company,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                ),
                              ),
                            if (task.type.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                task.typeLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (task.shortAssignee.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_outline,
                                    size: 14,
                                    color: colors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      task.shortAssignee,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _Pill(label: task.statusLabel, color: tone),
                          if (task.priority.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _Pill(
                              label: task.priorityLabel,
                              color: _priorityTone(task.priority, colors),
                              dot: false,
                            ),
                          ],
                          if (task.due != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _dayName(task.due!),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _overdue(task)
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _overdue(task)
                                    ? colors.danger
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _overdue(AseTask task) {
  final due = task.due;
  if (due == null) return false;
  if (task.status == 'completed' || task.status == 'cancelled') return false;
  final local = due.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return day.isBefore(today);
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.dot = true});

  final String label;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.soften(color),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'pending' => colors.warning,
    'in_progress' => colors.primary,
    'completed' => colors.success,
    'cancelled' => colors.textMuted,
    _ => colors.textSecondary,
  };
}

Color _priorityTone(String priority, ConnectsColors colors) {
  return switch (priority) {
    'urgent' => colors.danger,
    'high' => const Color(0xFFEA580C),
    'medium' => colors.warning,
    'low' => colors.textSecondary,
    _ => colors.textSecondary,
  };
}

class _TaskDetail extends StatelessWidget {
  const _TaskDetail({required this.task});

  final AseTask task;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(task.status, colors);
    final facts = _facts(task);
    final leadFacts = _leadFacts(task);
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.6,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, controller) {
        return Material(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: ListView(
            controller: controller,
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.soften(tone),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _initials(task.title),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: tone,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title.isEmpty ? 'Task' : task.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        if (task.company.isNotEmpty || task.contact.isNotEmpty)
                          Text(
                            [
                              task.company,
                              task.contact,
                            ].where((part) => part.isNotEmpty).join(' · '),
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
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
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Pill(label: task.statusLabel, color: tone),
                  if (task.priority.isNotEmpty)
                    _Pill(
                      label: task.priorityLabel,
                      color: _priorityTone(task.priority, colors),
                      dot: false,
                    ),
                  if (task.type.isNotEmpty)
                    _Pill(
                      label: task.typeLabel,
                      color: colors.primary,
                      dot: false,
                    ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Description'),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.soften(colors.caution, 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      task.description,
                      style: const TextStyle(fontSize: 14, height: 1.35),
                    ),
                  ),
                ),
              ],
              if (facts.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Details'),
                _FactPanel(rows: facts),
              ],
              if (leadFacts.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Lead'),
                _FactPanel(rows: leadFacts),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FactPanel extends StatelessWidget {
  const _FactPanel({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0) Divider(height: 1, color: colors.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      rows[index].$1,
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rows[index].$2,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}

List<(String, String)> _facts(AseTask task) {
  return [
    ('Assigned', task.assignee),
    ('Created by', task.createdBy),
    ('Created', task.createdAt == null ? '' : _fullDay(task.createdAt!)),
    ('Due', task.due == null ? '' : _fullDay(task.due!)),
    ('Completed', task.completedAt == null ? '' : _fullDay(task.completedAt!)),
    ('Closed by', task.closedBy),
  ].where((row) => row.$2.isNotEmpty).toList();
}

List<(String, String)> _leadFacts(AseTask task) {
  return [
    ('Company', task.company),
    ('Contact', task.contact),
    ('Phone', task.phone),
    ('Email', task.email),
    ('Lead status', task.leadStatus),
    ('Lead priority', task.leadPriority),
  ].where((row) => row.$2.isNotEmpty).toList();
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.query, required this.tasks});

  final _TaskQuery query;
  final List<AseTask> tasks;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.query.status;
  late String _priority = widget.query.priority;
  late String _type = widget.query.type;
  late String _assignee = widget.query.assignee;
  late DateTime? _from = widget.query.from;
  late DateTime? _to = widget.query.to;

  List<(String, String)> get _assignees {
    final people = <int, String>{};
    for (final task in widget.tasks) {
      final id = task.assigneeId;
      if (id == null || task.assignee.isEmpty) continue;
      people.putIfAbsent(id, () => task.assignee);
    }
    final rows = people.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    return [for (final row in rows) ('${row.key}', row.value)];
  }

  @override
  Widget build(BuildContext context) {
    final assignees = _assignees;
    final selectedName = assignees
        .where((row) => row.$1 == _assignee)
        .map((row) => row.$2)
        .firstOrNull;
    return ConnectsFilterSheet(
      onApply: () {
        Navigator.pop(
          context,
          _TaskQuery(
            status: _status,
            priority: _priority,
            type: _type,
            assignee: _assignee,
            from: _from,
            to: _to,
          ),
        );
      },
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('Pending', 'pending'),
            FilterOption('In Progress', 'in_progress'),
            FilterOption('Completed', 'completed'),
            FilterOption('Cancelled', 'cancelled'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        ConnectsChoiceGroup(
          label: 'Priority',
          selected: _priority,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('Low', 'low'),
            FilterOption('Medium', 'medium'),
            FilterOption('High', 'high'),
            FilterOption('Urgent', 'urgent'),
          ],
          onChanged: (value) => setState(() => _priority = value),
        ),
        ConnectsChoiceGroup(
          label: 'Type',
          selected: _type,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('Call', 'call'),
            FilterOption('Email', 'email'),
            FilterOption('Meeting', 'meeting'),
            FilterOption('Research', 'research'),
            FilterOption('Proposal', 'proposal'),
            FilterOption('Follow Up', 'followup'),
            FilterOption('Other', 'other'),
          ],
          onChanged: (value) => setState(() => _type = value),
        ),
        if (assignees.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Assigned to',
            value: selectedName ?? '',
            placeholder: 'All assignees',
            options: ['All assignees', for (final row in assignees) row.$2],
            onChanged: (name) {
              if (name == 'All assignees') {
                setState(() => _assignee = 'all');
                return;
              }
              final match = assignees.where((row) => row.$2 == name);
              setState(
                () => _assignee = match.isEmpty ? 'all' : match.first.$1,
              );
            },
          ),
        ],
        _DateFilter(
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
            'Due date',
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
                          chosen ? _rangeName(from, to)! : 'All dates',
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

String? _rangeName(DateTime? from, DateTime? to) {
  if (from == null && to == null) return null;
  final start = from ?? to!;
  final end = to ?? from!;
  if (start.year == end.year &&
      start.month == end.month &&
      start.day == end.day) {
    return _dayName(start);
  }
  return '${_dayName(start)} – ${_dayName(end)}';
}

String _dayName(DateTime value) {
  final local = value.toLocal();
  return '${monthShort[local.month - 1]} ${local.day}';
}

String _fullDay(DateTime value) {
  final local = value.toLocal();
  return '${monthShort[local.month - 1]} ${local.day}, ${local.year}';
}

String _initials(String name) {
  final parts = name
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2);
  final letters = parts.map((part) => part[0].toUpperCase()).join();
  return letters.isEmpty ? 'T' : letters;
}
