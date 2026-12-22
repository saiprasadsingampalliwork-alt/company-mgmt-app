import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _search = TextEditingController();
  _TaskFilter _filter = _TaskFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _active =>
      _filter.quick != 'All Time' ||
      _filter.status != 'All Status' ||
      _filter.priority != 'All Priority' ||
      _filter.type != 'All Types' ||
      _filter.month != null ||
      _filter.from != null ||
      _filter.to != null;

  (DateTime?, DateTime?) get _range {
    if (_filter.from != null || _filter.to != null) {
      return (_filter.from, _filter.to);
    }
    final month = _filter.month;
    if (month != null) {
      return (
        DateTime(month.year, month.month),
        DateTime(month.year, month.month + 1, 0),
      );
    }
    return quickRange(_filter.quick);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final pending = model.tasks
        .where((task) => task.status == 'Pending')
        .length;
    final progress = model.tasks
        .where((task) => task.status == 'In progress')
        .length;
    final completed = model.tasks
        .where((task) => task.status == 'Completed')
        .length;
    final range = _range;
    final visible = model.tasks.where((task) {
      final statusOk =
          _filter.status == 'All Status' || task.status == _filter.status;
      final priorityOk =
          _filter.priority == 'All Priority' ||
          task.priority == _filter.priority;
      final typeOk = _filter.type == 'All Types' || task.type == _filter.type;
      return statusOk &&
          priorityOk &&
          typeOk &&
          withinRange(task.due, range.$1, range.$2) &&
          matchesQuery(_search.text, [
            task.title,
            task.company,
            task.type,
            task.assignee,
          ]);
    }).toList();

    return ConnectsPage(
      children: [
        ConnectsButton(
          label: 'Add Task',
          icon: Icons.add,
          onPressed: () => showConnectsSheet(context, const _TaskForm()),
        ),
        Text(
          '$pending pending · $progress in progress · $completed completed',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        Row(
          children: [
            Expanded(
              child: ConnectsSearchField(
                hint: 'Search tasks',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            _TaskFilterButton(
              active: _active,
              onPressed: () async {
                final result = await showConnectsSheet<_TaskFilter>(
                  context,
                  _TaskFilterSheet(initial: _filter),
                );
                if (result == null) return;
                setState(() => _filter = result);
              },
            ),
          ],
        ),
        Text(
          '${visible.length} task(s)',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        if (visible.isEmpty)
          ConnectsCard(
            child: Text(
              'No tasks match these filters.',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          )
        else
          for (final task in visible) _TaskCard(task: task),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                _Meta(icon: Icons.apartment_outlined, text: task.company),
                const SizedBox(height: 2),
                _Meta(icon: Icons.person_outline, text: task.assignee),
                const SizedBox(height: 2),
                _Meta(
                  icon: Icons.calendar_today_outlined,
                  text: formatFullDate(task.due),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TaskAction(
                    tooltip: 'View',
                    icon: Icons.visibility_outlined,
                    onPressed: () =>
                        showConnectsSheet(context, _TaskDetail(task: task)),
                  ),
                  _TaskAction(
                    tooltip: 'Edit',
                    icon: Icons.edit_outlined,
                    onPressed: () =>
                        showConnectsSheet(context, _TaskForm(existing: task)),
                  ),
                  _TaskAction(
                    tooltip: 'Delete',
                    icon: Icons.delete_outline,
                    color: colors.danger,
                    onPressed: () => _confirmDelete(context, task),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ConnectsStatusChip(
                label: task.priority,
                color: taskPriorityColor(task.priority, colors),
              ),
              const SizedBox(height: 6),
              ConnectsStatusChip(
                label: taskStatusLabel(task.status),
                color: taskStatusColor(task.status, colors),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: 14, color: colors.textMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _TaskAction extends StatelessWidget {
  const _TaskAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(icon, size: 18, color: color ?? context.colors.textSecondary),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, TaskItem task) async {
  final colors = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Delete task'),
        content: Text('Delete "${task.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: colors.danger)),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  AppScope.of(context).deleteTask(task.id);
}

class _TaskDetail extends StatelessWidget {
  const _TaskDetail({required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsSheetFrame(
      title: task.title,
      footer: ConnectsButton(
        label: 'Close',
        primary: false,
        onPressed: () => Navigator.pop(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ConnectsStatusChip(
                label: taskStatusLabel(task.status),
                color: taskStatusColor(task.status, colors),
              ),
              ConnectsStatusChip(
                label: task.priority,
                color: taskPriorityColor(task.priority, colors),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Line('Project', task.company),
          _Line('Assigned to', task.assignee),
          _Line('Type', task.type),
          _Line('Due', formatFullDate(task.due)),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: context.colors.textSecondary,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskFilter {
  String quick = 'All Time';
  String status = 'All Status';
  String priority = 'All Priority';
  String type = 'All Types';
  DateTime? month;
  DateTime? from;
  DateTime? to;

  _TaskFilter copy() {
    return _TaskFilter()
      ..quick = quick
      ..status = status
      ..priority = priority
      ..type = type
      ..month = month
      ..from = from
      ..to = to;
  }
}

class _TaskFilterSheet extends StatefulWidget {
  const _TaskFilterSheet({required this.initial});

  final _TaskFilter initial;

  @override
  State<_TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<_TaskFilterSheet> {
  late final _TaskFilter _draft = widget.initial.copy();

  bool get _rangeValid {
    final from = _draft.from;
    final to = _draft.to;
    if (from == null || to == null) return true;
    return !dateOnly(from).isAfter(dateOnly(to));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final year = DateTime.now().year;
    final monthLabel = _draft.month == null
        ? 'Any month'
        : '${monthNames[_draft.month!.month - 1]} ${_draft.month!.year}';
    return ConnectsSheetFrame(
      title: 'Advanced Filters',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Clear All',
              primary: false,
              onPressed: () => setState(() {
                _draft
                  ..quick = 'All Time'
                  ..status = 'All Status'
                  ..priority = 'All Priority'
                  ..type = 'All Types'
                  ..month = null
                  ..from = null
                  ..to = null;
              }),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Apply',
              onPressed: _rangeValid
                  ? () => Navigator.pop(context, _draft)
                  : null,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Select',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final option in kQuickRanges)
                ChoiceChip(
                  label: Text(option),
                  selected:
                      _draft.quick == option &&
                      _draft.month == null &&
                      _draft.from == null &&
                      _draft.to == null,
                  onSelected: (_) => setState(() {
                    _draft
                      ..quick = option
                      ..month = null
                      ..from = null
                      ..to = null;
                  }),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color:
                        _draft.quick == option &&
                            _draft.month == null &&
                            _draft.from == null &&
                            _draft.to == null
                        ? Colors.white
                        : colors.textPrimary,
                  ),
                  selectedColor: colors.primary,
                  backgroundColor: colors.surface,
                  side: BorderSide(color: colors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ConnectsSelectField(
            label: 'Task Status',
            value: _draft.status,
            options: const ['All Status', ...kTaskStatuses],
            onChanged: (value) => setState(() => _draft.status = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Priority',
            value: _draft.priority,
            options: const ['All Priority', ...kPriorities],
            onChanged: (value) => setState(() => _draft.priority = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Task Type',
            value: _draft.type,
            options: const ['All Types', ...kTaskTypes],
            onChanged: (value) => setState(() => _draft.type = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Filter by Month',
            value: monthLabel,
            options: [
              'Any month',
              for (var month = 1; month <= 12; month++)
                '${monthNames[month - 1]} $year',
            ],
            onChanged: (value) => setState(() {
              if (value == 'Any month') {
                _draft.month = null;
              } else {
                final index = monthNames.indexWhere(
                  (name) => value.startsWith(name),
                );
                _draft.month = DateTime(year, index + 1);
                _draft.from = null;
                _draft.to = null;
              }
            }),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'From',
            value: _draft.from,
            onChanged: (value) => setState(() => _draft.from = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'To',
            value: _draft.to,
            error: _rangeValid ? null : 'The end date is before the start date',
            onChanged: (value) => setState(() => _draft.to = value),
          ),
        ],
      ),
    );
  }
}

class _TaskFilterButton extends StatelessWidget {
  const _TaskFilterButton({required this.active, required this.onPressed});

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: active ? colors.primary : colors.border),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list,
                  size: 18,
                  color: active ? colors.primary : colors.textPrimary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? colors.primary : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String taskStatusLabel(String status) =>
    status == 'In progress' ? 'In Progress' : status;

Color taskStatusColor(String status, ConnectsColors colors) {
  switch (status) {
    case 'Pending':
      return colors.warning;
    case 'Completed':
      return colors.success;
    default:
      return colors.accent;
  }
}

Color taskPriorityColor(String priority, ConnectsColors colors) {
  switch (priority) {
    case 'High':
      return colors.danger;
    case 'Low':
      return colors.textSecondary;
    default:
      return colors.caution;
  }
}

class _TaskForm extends StatefulWidget {
  const _TaskForm({this.existing});

  final TaskItem? existing;

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _project = TextEditingController(
    text: widget.existing?.company ?? '',
  );
  late String _assignee = widget.existing?.assignee ?? kAssignees.first;
  late String _status = widget.existing?.status ?? 'Pending';
  late String _priority = widget.existing?.priority ?? 'Medium';
  late String _type = widget.existing?.type ?? kTaskTypes.first;
  late DateTime? _due = widget.existing?.due;

  @override
  void dispose() {
    _title.dispose();
    _project.dispose();
    super.dispose();
  }

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _project.text.trim().isNotEmpty &&
      _due != null;

  void _save() {
    final model = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final task = TaskItem(
      id: widget.existing?.id ?? model.nextId('task'),
      title: _title.text.trim(),
      company: _project.text.trim(),
      assignee: _assignee,
      status: _status,
      priority: _priority,
      type: _type,
      due: _due!,
    );
    if (widget.existing == null) {
      model.addTask(task);
    } else {
      model.updateTask(task);
    }
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(widget.existing == null ? 'Task added' : 'Task updated'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return ConnectsSheetFrame(
      title: editing ? 'Edit Task' : 'Add Task',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Cancel',
              primary: false,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: editing ? 'Save' : 'Add Task',
              onPressed: _valid ? _save : null,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsTextField(
            label: 'Task title',
            hint: 'e.g., Follow up on site visit',
            controller: _title,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Project',
            hint: 'e.g., Koushik Residency',
            controller: _project,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Assigned to',
            value: _assignee,
            options: kAssignees,
            onChanged: (value) => setState(() => _assignee = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'Due date',
            value: _due,
            placeholder: 'Select date',
            onChanged: (value) => setState(() => _due = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Priority',
            value: _priority,
            options: kPriorities,
            onChanged: (value) => setState(() => _priority = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Status',
            value: _status,
            options: kTaskStatuses,
            onChanged: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Type',
            value: _type,
            options: kTaskTypes,
            onChanged: (value) => setState(() => _type = value),
          ),
        ],
      ),
    );
  }
}
