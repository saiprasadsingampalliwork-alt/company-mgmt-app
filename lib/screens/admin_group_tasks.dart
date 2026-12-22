import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Eswari Group tasks. The book is already on the device, so filters stay here.
class AdminGroupTasks extends StatefulWidget {
  const AdminGroupTasks({
    super.key,
    required this.tasks,
    this.projects = const [],
    this.people = const [],
  });

  final List<GroupTask> tasks;
  final List<GroupProject> projects;
  final List<AdminPerson> people;

  @override
  State<AdminGroupTasks> createState() => _AdminGroupTasksState();
}

class _AdminGroupTasksState extends State<AdminGroupTasks> {
  final _search = TextEditingController();
  String _status = 'all';
  String _project = 'all';
  String _assignee = 'all';
  String _due = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _project != 'all' ||
      _assignee != 'all' ||
      _due != 'all';

  List<GroupTask> get _visible {
    final query = _search.text.trim().toLowerCase();
    final projectId = int.tryParse(_project);
    return widget.tasks.where((task) {
      final project = _projectNameOf(task).toLowerCase();
      final named =
          query.isEmpty ||
          task.name.toLowerCase().contains(query) ||
          task.phone.toLowerCase().contains(query) ||
          task.email.toLowerCase().contains(query) ||
          project.contains(query);
      final status = _status == 'all' || task.status == _status;
      final projectMatch =
          _project == 'all' ||
          (projectId != null && task.projectId == projectId);
      final assignee =
          _assignee == 'all' ||
          (_assignee == 'unassigned' &&
              task.assigneeId == null &&
              task.assignee.isEmpty) ||
          task.assigneeId?.toString() == _assignee;
      return named && status && projectMatch && assignee && _dueMatches(task);
    }).toList();
  }

  bool _dueMatches(GroupTask task) {
    if (_due == 'all') return true;
    final visit = task.visitDate;
    if (visit == null) return false;
    final day = DateTime(visit.year, visit.month, visit.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = today.add(const Duration(days: 7));
    return switch (_due) {
      'overdue' => day.isBefore(today),
      'today' => day == today,
      'this_week' => !day.isBefore(today) && !day.isAfter(week),
      'upcoming' => day.isAfter(today),
      _ => true,
    };
  }

  List<({String id, String name})> get _assignees {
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

  String _projectNameOf(GroupTask task) {
    if (task.projectName.isNotEmpty) return task.projectName;
    for (final project in widget.projects) {
      if (project.id == task.projectId && project.name.isNotEmpty) {
        return project.name;
      }
    }
    return '-';
  }

  String _filterLabel() {
    return [
      _statusName(_status),
      _projectLabel(_project),
      _assigneeLabel(_assignee),
      _dueName(_due),
    ].join(' · ');
  }

  String _projectLabel(String id) {
    if (id == 'all') return 'All projects';
    for (final project in widget.projects) {
      if ('${project.id}' == id) return project.name;
    }
    return 'Project';
  }

  String _assigneeLabel(String id) {
    if (id == 'all') return 'All assignees';
    if (id == 'unassigned') return 'Unassigned';
    for (final person in _assignees) {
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
        project: _project,
        assignee: _assignee,
        due: _due,
        projects: widget.projects,
        assignees: _assignees,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _project = picked.project;
      _assignee = picked.assignee;
      _due = picked.due;
    });
  }

  Future<void> _openTask(GroupTask task) {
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
            return _TaskDetail(
              task: task,
              project: _projectNameOf(task),
              scrollController: scrollController,
            );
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
      onPressed: () => editGroupTask(context),
      importLabel: 'Import tasks',
      onImport: () => importGroupTasks(context),
      child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ConnectsSearchField(
                hint: 'Search tasks by title, company, contact...',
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
                  project: _projectNameOf(task),
                  onTap: () => _openTask(task),
                  actions: AdminWriteBar(
                    forManager: true,
                    onEdit: () => editGroupTask(context, task),
                    onDelete: admin ? () => deleteGroupTask(context, task) : null,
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
    required this.project,
    required this.assignee,
    required this.due,
  });

  final String status;
  final String project;
  final String assignee;
  final String due;
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.project,
    required this.onTap,
    this.actions,
  });

  final GroupTask task;
  final String project;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(task.status, colors);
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
                  task.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _Pill(label: task.statusLabel, tone: tone),
            ],
          ),
          if (task.phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            ConnectsPhone(
              task.phone,
              style: const TextStyle(fontSize: 13),
            ),
          ],
          if (task.email.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              task.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  project,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                task.visitDate == null ? '-' : _shortDay(task.visitDate!),
                style: TextStyle(fontSize: 12, color: colors.textMuted),
              ),
            ],
          ),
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
  const _TaskDetail({
    required this.task,
    required this.project,
    required this.scrollController,
  });

  final GroupTask task;
  final String project;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(task.status, colors);
    final email = task.email.isEmpty ? 'Not provided' : task.email;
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
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.soften(colors.primary, 0.12),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.person_outline,
                    size: 20,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _Pill(label: task.statusLabel, tone: tone),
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
          const SizedBox(height: 8),
          Text(
            'View detailed information about this task including lead contact details, requirements, and task notes.',
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: colors.textSecondary,
            ),
          ),
          const _Section('Contact information'),
          _Tile('Name', task.name),
          _Tile('Phone', task.phone.isEmpty ? '-' : task.phone, dial: task.phone.isNotEmpty),
          _Tile('Email', email),
          if (task.sourceLabel.isNotEmpty)
            _Tile('Lead Source', task.sourceLabel),
          const _Section('Customer contact details'),
          _Tile('Name', task.name, icon: Icons.person_outline),
          _Tile(
            'Phone Number',
            task.phone.isEmpty ? '-' : task.phone,
            icon: Icons.phone_outlined,
            emphasize: task.phone.isNotEmpty,
            dial: task.phone.isNotEmpty,
          ),
          _Tile('Email Address', email, icon: Icons.mail_outline),
          if (task.sourceLabel.isNotEmpty)
            _Tile(
              'Lead Source',
              task.sourceLabel,
              icon: Icons.campaign_outlined,
            ),
          const _Section('Property requirements'),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  'Type',
                  task.typeLabel,
                  icon: Icons.apartment_outlined,
                  gap: 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tile(
                  'BHK',
                  task.bhkLabel,
                  icon: Icons.apartment_outlined,
                  gap: 0,
                ),
              ),
            ],
          ),
          _Tile('Budget', task.budgetLabel, icon: Icons.currency_rupee),
          const _Section('Task details'),
          _Tile('Project', project, icon: Icons.apartment_outlined),
          _Tile(
            'Visit Date',
            task.visitDate == null ? '-' : _longDay(task.visitDate!),
            icon: Icons.calendar_today_outlined,
          ),
          const _Section('Timeline'),
          _Tile(
            'Created',
            _longDayOrDash(task.createdAt),
            icon: Icons.schedule,
          ),
          _Tile(
            'Last Updated',
            _longDayOrDash(task.updatedAt),
            icon: Icons.schedule,
          ),
          const _Section('Assigned to'),
          _Tile(
            'Assigned to',
            task.assignee.trim().isEmpty ? 'Unassigned' : task.assignee,
            icon: Icons.badge_outlined,
          ),
          if (task.description.isNotEmpty) ...[
            const _Section('Notes'),
            _Tile('Note', task.description, icon: Icons.notes_outlined),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 2),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w700,
          color: colors.textMuted,
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(
    this.label,
    this.value, {
    this.icon,
    this.emphasize = false,
    this.gap = 8,
    this.dial = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool emphasize;
  final double gap;
  final bool dial;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: colors.primary),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    dial
                        ? ConnectsPhone(
                            value,
                            style: TextStyle(
                              fontSize: emphasize ? 16 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : Text(
                            value,
                            style: TextStyle(
                              fontSize: emphasize ? 16 : 14,
                              fontWeight: FontWeight.w600,
                              color: emphasize
                                  ? colors.primary
                                  : colors.textPrimary,
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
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
    required this.project,
    required this.assignee,
    required this.due,
    required this.projects,
    required this.assignees,
  });

  final String status;
  final String project;
  final String assignee;
  final String due;
  final List<GroupProject> projects;
  final List<({String id, String name})> assignees;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _project = widget.project;
  late String _assignee = widget.assignee;
  late String _due = widget.due;

  @override
  Widget build(BuildContext context) {
    final projectName = _project == 'all'
        ? 'All projects'
        : widget.projects
                  .where((project) => '${project.id}' == _project)
                  .map((project) => project.name)
                  .firstOrNull ??
              'Project';
    final assigneeName = _assignee == 'all'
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
          project: _project,
          assignee: _assignee,
          due: _due,
        ),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('In Progress', 'in_progress'),
            FilterOption('Site Visit', 'site_visit'),
            FilterOption('Family Visit', 'family_visit'),
            FilterOption('Perfect F. Visit', 'perfect_family_visit'),
            FilterOption('Completed', 'completed'),
            FilterOption('Rejected', 'rejected'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Project',
            value: projectName,
            options: [
              'All projects',
              for (final project in widget.projects) project.name,
            ],
            onChanged: (value) {
              setState(() {
                if (value == 'All projects') {
                  _project = 'all';
                } else {
                  _project =
                      '${widget.projects.firstWhere((project) => project.name == value).id}';
                }
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Assignee',
            value: assigneeName,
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
          label: 'Due date',
          selected: _due,
          options: const [
            FilterOption('All dates', 'all'),
            FilterOption('Overdue', 'overdue'),
            FilterOption('Today', 'today'),
            FilterOption('This week', 'this_week'),
            FilterOption('Upcoming', 'upcoming'),
          ],
          onChanged: (value) => setState(() => _due = value),
        ),
      ],
    );
  }
}

String _statusName(String id) {
  return switch (id) {
    'in_progress' => 'In Progress',
    'site_visit' => 'Site Visit',
    'family_visit' => 'Family Visit',
    'perfect_family_visit' => 'Perfect F. Visit',
    'completed' => 'Completed',
    'rejected' => 'Rejected',
    _ => 'All status',
  };
}

String _dueName(String id) {
  return switch (id) {
    'overdue' => 'Overdue',
    'today' => 'Today',
    'this_week' => 'This week',
    'upcoming' => 'Upcoming',
    _ => 'All dates',
  };
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'in_progress' => colors.primary,
    'site_visit' => colors.accent,
    'family_visit' => colors.warning,
    'perfect_family_visit' => const Color(0xFFDB2777),
    'completed' => colors.success,
    'rejected' => colors.danger,
    _ => colors.textSecondary,
  };
}

String _shortDay(DateTime day) {
  final local = day.toLocal();
  final date = local.day.toString().padLeft(2, '0');
  return '${monthShort[local.month - 1]} $date';
}

String _longDay(DateTime day) {
  final local = day.toLocal();
  final date = local.day.toString().padLeft(2, '0');
  return '${monthShort[local.month - 1]} $date, ${local.year}';
}

String _longDayOrDash(DateTime? day) => day == null ? '-' : _longDay(day);
