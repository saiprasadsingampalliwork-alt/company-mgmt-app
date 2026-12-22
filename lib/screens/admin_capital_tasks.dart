import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_record_forms.dart';

/// Eswari Capital tasks. The book is already loaded, and filters stay on the device.
class AdminCapitalTasks extends StatefulWidget {
  const AdminCapitalTasks({
    super.key,
    required this.tasks,
    this.people = const [],
  });

  final List<CapitalTask> tasks;
  final List<AdminPerson> people;

  @override
  State<AdminCapitalTasks> createState() => _AdminCapitalTasksState();
}

class _AdminCapitalTasksState extends State<AdminCapitalTasks> {
  final _search = TextEditingController();
  String _status = 'all';
  String _priority = 'all';
  String _assignee = 'all';
  String _link = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _priority != 'all' ||
      _assignee != 'all' ||
      _link != 'all';

  List<CapitalTask> get _visible {
    final query = _search.text.trim().toLowerCase();
    return widget.tasks.where((task) {
      final named =
          query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query) ||
          task.assignee.toLowerCase().contains(query) ||
          task.loanName.toLowerCase().contains(query) ||
          task.loanPhone.toLowerCase().contains(query) ||
          task.serviceName.toLowerCase().contains(query);
      final status = _status == 'all' || task.status == _status;
      final priority = _priority == 'all' || task.priority == _priority;
      final assignee =
          _assignee == 'all' ||
          (_assignee == 'unassigned' && task.assignee.trim().isEmpty) ||
          task.assigneeId?.toString() == _assignee;
      final link =
          _link == 'all' ||
          (_link == 'loan' && task.linkedLoan) ||
          (_link == 'service' && task.linkedService) ||
          (_link == 'none' && !task.linkedLoan && !task.linkedService);
      return named && status && priority && assignee && link;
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
    for (final task in widget.tasks) {
      final id = task.assigneeId?.toString();
      if (id == null || task.assignee.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: task.assignee));
    }
    choices.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return choices;
  }

  String _filterLabel() {
    return [
      _statusName(_status),
      _priorityName(_priority),
      _assigneeName(_assignee),
      _linkName(_link),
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

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<_TaskFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        status: _status,
        priority: _priority,
        assignee: _assignee,
        link: _link,
        assignees: _assigneeChoices,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _priority = picked.priority;
      _assignee = picked.assignee;
      _link = picked.link;
    });
  }

  Future<void> _openTask(CapitalTask task) {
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
            return _TaskDetail(task: task, scrollController: scrollController);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tasks = _visible;
    final caption = tasks.length == 1 ? '1 task' : '${tasks.length} tasks';
    final admin = adminCanWrite(context);
    return AdminCreateFab(
      label: 'Add task',
      forManager: true,
      onPressed: () => editCapitalTask(context),
      importLabel: 'Import tasks',
      onImport: () => importCapitalTasks(context),
      child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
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
                      'Task List',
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
        if (tasks.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Text(
                  widget.tasks.isEmpty
                      ? 'No tasks available'
                      : 'No tasks found',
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
                final task = tasks[index ~/ 2];
                return _TaskCard(
                  task: task,
                  onTap: () => _openTask(task),
                  actions: AdminWriteBar(
                    forManager: true,
                    onEdit: () => editCapitalTask(context, task),
                    onDelete: admin
                        ? () => deleteCapitalTask(context, task)
                        : null,
                  ),
                );
              }, childCount: tasks.length * 2 - 1),
            ),
          ),
      ],
      ),
    );
  }
}

class _TaskFilter {
  const _TaskFilter({
    required this.status,
    required this.priority,
    required this.assignee,
    required this.link,
  });

  final String status;
  final String priority;
  final String assignee;
  final String link;
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap, this.actions});

  final CapitalTask task;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final due = task.due == null
        ? ''
        : 'Due ${formatFullDate(task.due!.toLocal())}';
    final link = task.loanName.isNotEmpty
        ? 'Loan · ${task.loanName}'
        : task.serviceName.isNotEmpty
        ? 'Service · ${task.serviceName}'
        : '';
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
                  task.title.isEmpty ? 'Untitled' : task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _Pill(
                label: task.statusLabel,
                tone: _statusTone(task.status, colors),
              ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          ],
          if (task.priorityLabel.isNotEmpty || due.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (task.priorityLabel.isNotEmpty)
                  _Pill(
                    label: task.priorityLabel,
                    tone: _priorityTone(task.priority, colors),
                  ),
                if (due.isNotEmpty) ...[
                  if (task.priorityLabel.isNotEmpty) const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      due,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (link.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              link,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            task.assignee.trim().isEmpty
                ? 'Unassigned'
                : 'Assigned: ${task.assignee}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _TaskDetail extends StatelessWidget {
  const _TaskDetail({required this.task, required this.scrollController});

  final CapitalTask task;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title.isEmpty ? 'Untitled' : task.title,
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
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill(
                label: task.statusLabel,
                tone: _statusTone(task.status, colors),
              ),
              if (task.priorityLabel.isNotEmpty)
                _Pill(
                  label: task.priorityLabel,
                  tone: _priorityTone(task.priority, colors),
                ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              task.description,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
          if (task.loanName.isNotEmpty || task.loanPhone.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Panel(
              title: 'Loan',
              rows: [
                if (task.loanName.isNotEmpty) ('Name', task.loanName),
                if (task.loanPhone.isNotEmpty) ('Phone', task.loanPhone),
              ],
            ),
          ],
          if (task.serviceName.isNotEmpty || task.serviceType.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Panel(
              title: 'Service',
              rows: [
                if (task.serviceName.isNotEmpty) ('Client', task.serviceName),
                if (task.serviceType.isNotEmpty) ('Type', task.serviceType),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  'Assigned to',
                  task.assignee.trim().isEmpty ? 'Unassigned' : task.assignee,
                ),
              ),
              if (task.due != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _Tile('Due', formatFullDate(task.due!.toLocal())),
                ),
              ],
            ],
          ),
          if (task.createdAt != null) ...[
            const SizedBox(height: 8),
            _Tile('Created', formatFullDate(task.createdAt!.toLocal())),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
                color: colors.textMuted,
              ),
            ),
            for (final row in rows) ...[
              const SizedBox(height: 8),
              Text(
                row.$1,
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
              const SizedBox(height: 1),
              Text(
                row.$2,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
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
    required this.priority,
    required this.assignee,
    required this.link,
    required this.assignees,
  });

  final String status;
  final String priority;
  final String assignee;
  final String link;
  final List<({String id, String name})> assignees;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _priority = widget.priority;
  late String _assignee = widget.assignee;
  late String _link = widget.link;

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
        _TaskFilter(
          status: _status,
          priority: _priority,
          assignee: _assignee,
          link: _link,
        ),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('In Progress', 'in_progress'),
            FilterOption('Follow Up', 'follow_up'),
            FilterOption('Document Collection', 'document_collection'),
            FilterOption('Processing', 'processing'),
            FilterOption('Completed', 'completed'),
            FilterOption('Rejected', 'rejected'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        ConnectsChoiceGroup(
          label: 'Priority',
          selected: _priority,
          options: const [
            FilterOption('All priorities', 'all'),
            FilterOption('Low', 'low'),
            FilterOption('Medium', 'medium'),
            FilterOption('High', 'high'),
            FilterOption('Urgent', 'urgent'),
          ],
          onChanged: (value) => setState(() => _priority = value),
        ),
        ConnectsChoiceGroup(
          label: 'Link',
          selected: _link,
          options: const [
            FilterOption('All links', 'all'),
            FilterOption('Linked to loan', 'loan'),
            FilterOption('Linked to service', 'service'),
            FilterOption('Unlinked', 'none'),
          ],
          onChanged: (value) => setState(() => _link = value),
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
        'in_progress': 'In Progress',
        'follow_up': 'Follow Up',
        'document_collection': 'Document Collection',
        'processing': 'Processing',
        'completed': 'Completed',
        'rejected': 'Rejected',
      }[status] ??
      'All status';
}

String _priorityName(String priority) {
  return const {
        'all': 'All priorities',
        'low': 'Low',
        'medium': 'Medium',
        'high': 'High',
        'urgent': 'Urgent',
      }[priority] ??
      'All priorities';
}

String _linkName(String link) {
  return const {
        'all': 'All links',
        'loan': 'Linked to loan',
        'service': 'Linked to service',
        'none': 'Unlinked',
      }[link] ??
      'All links';
}

Color _priorityTone(String priority, ConnectsColors colors) {
  return switch (priority) {
    'low' => colors.textSecondary,
    'medium' => colors.caution,
    'high' => colors.warning,
    'urgent' => colors.danger,
    _ => colors.textSecondary,
  };
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'in_progress' => colors.primary,
    'follow_up' => colors.caution,
    'document_collection' => colors.warning,
    'processing' => colors.accent,
    'completed' => colors.success,
    'rejected' => colors.danger,
    _ => colors.textSecondary,
  };
}
