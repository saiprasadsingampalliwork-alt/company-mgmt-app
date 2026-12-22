import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Eswari Group property leads. The book is already on the device, so filters stay here.
class AdminGroupLeads extends StatefulWidget {
  const AdminGroupLeads({
    super.key,
    required this.leads,
    this.projects = const [],
    this.people = const [],
  });

  final List<GroupLead> leads;
  final List<GroupProject> projects;
  final List<AdminPerson> people;

  @override
  State<AdminGroupLeads> createState() => _AdminGroupLeadsState();
}

class _AdminGroupLeadsState extends State<AdminGroupLeads> {
  final _search = TextEditingController();
  String _status = 'all';
  String _conversion = 'all';
  String _project = 'all';
  String _user = 'all';
  DateTime? _from;
  DateTime? _to;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _conversion != 'all' ||
      _project != 'all' ||
      _user != 'all' ||
      _from != null ||
      _to != null;

  int _count(String status) =>
      widget.leads.where((lead) => lead.status == status).length;

  List<GroupLead> get _visible {
    final query = _search.text.trim().toLowerCase();
    final projectId = int.tryParse(_project);
    return widget.leads.where((lead) {
      final named =
          query.isEmpty ||
          lead.name.toLowerCase().contains(query) ||
          lead.phone.toLowerCase().contains(query) ||
          lead.email.toLowerCase().contains(query);
      final status = _status == 'all' || lead.status == _status;
      final conversion =
          _conversion == 'all' ||
          (_conversion == 'converted' && lead.converted) ||
          (_conversion == 'not_converted' && !lead.converted);
      final project =
          _project == 'all' ||
          (projectId != null && lead.projectIds.contains(projectId));
      final user =
          _user == 'all' ||
          (_user == 'unassigned' &&
              lead.assigneeId == null &&
              lead.assignee.isEmpty) ||
          lead.assigneeId?.toString() == _user;
      return named &&
          status &&
          conversion &&
          project &&
          user &&
          _inRange(lead.createdAt);
    }).toList();
  }

  bool _inRange(DateTime? created) {
    if (_from == null && _to == null) return true;
    if (created == null) return false;
    final day = DateTime(
      created.toLocal().year,
      created.toLocal().month,
      created.toLocal().day,
    );
    if (_from != null && day.isBefore(_from!)) return false;
    if (_to != null && day.isAfter(_to!)) return false;
    return true;
  }

  List<({String id, String name})> get _users {
    final seen = <String>{};
    final choices = <({String id, String name})>[];
    for (final person in widget.people) {
      final id = person.recordId?.toString();
      if (id == null || person.name.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: person.name));
    }
    for (final lead in widget.leads) {
      final id = lead.assigneeId?.toString();
      if (id == null || lead.assignee.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: lead.assignee));
    }
    choices.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return choices;
  }

  String _filterLabel() {
    final parts = <String>[
      _statusName(_status),
      _conversion == 'converted'
          ? 'Converted to task'
          : _conversion == 'not_converted'
          ? 'Not converted'
          : 'All leads',
      _projectName(_project),
      _userName(_user),
    ];
    final range = _rangeName(_from, _to);
    if (range != null) parts.add(range);
    return parts.join(' · ');
  }

  String _projectName(String id) {
    if (id == 'all') return 'All projects';
    for (final project in widget.projects) {
      if ('${project.id}' == id) return project.name;
    }
    return 'Project';
  }

  String _userName(String id) {
    if (id == 'all') return 'All users';
    if (id == 'unassigned') return 'Unassigned';
    for (final person in _users) {
      if (person.id == id) return person.name;
    }
    return 'User';
  }

  void _toggleStatus(String status) {
    setState(() => _status = _status == status ? 'all' : status);
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<_LeadFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        status: _status,
        conversion: _conversion,
        project: _project,
        user: _user,
        from: _from,
        to: _to,
        projects: widget.projects,
        users: _users,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _conversion = picked.conversion;
      _project = picked.project;
      _user = picked.user;
      _from = picked.from;
      _to = picked.to;
    });
  }

  String _projectLine(GroupLead lead) {
    final names = <String>[];
    for (final id in lead.projectIds) {
      for (final project in widget.projects) {
        if (project.id == id && project.name.isNotEmpty) {
          names.add(project.name);
          break;
        }
      }
    }
    if (names.isEmpty) return '-';
    if (names.length <= 2) return names.join(', ');
    return '${names.first} +${names.length - 1} more';
  }

  Future<void> _openLead(GroupLead lead) {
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
            return _LeadDetail(
              lead: lead,
              projects: _projectLine(lead),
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
    final leads = _visible;
    final caption = leads.length == 1 ? '1 lead' : '${leads.length} leads';
    final admin = adminCanWrite(context);
    return AdminCreateFab(
      label: 'Add lead',
      forManager: true,
      forStaff: true,
      onPressed: () => editGroupLead(context),
      importLabel: 'Import leads',
      onImport: () => importGroupLeads(context),
      child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ConnectsGrid(
                columns: 4,
                children: [
                  _Stat(
                    label: 'New',
                    value: '${_count('new')}',
                    valueColor: colors.success,
                    selected: _status == 'new',
                    onTap: () => _toggleStatus('new'),
                  ),
                  _Stat(
                    label: 'Hot',
                    value: '${_count('hot')}',
                    valueColor: colors.danger,
                    selected: _status == 'hot',
                    onTap: () => _toggleStatus('hot'),
                  ),
                  _Stat(
                    label: 'Warm',
                    value: '${_count('warm')}',
                    valueColor: colors.warning,
                    selected: _status == 'warm',
                    onTap: () => _toggleStatus('warm'),
                  ),
                  _Stat(
                    label: 'Cold',
                    value: '${_count('cold')}',
                    valueColor: colors.primary,
                    selected: _status == 'cold',
                    onTap: () => _toggleStatus('cold'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConnectsSearchField(
                hint: 'Search by name, phone, email...',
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
                      'Lead List',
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
        if (leads.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Text(
                  widget.leads.isEmpty
                      ? 'No leads available'
                      : 'No leads found',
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
                final lead = leads[index ~/ 2];
                return _LeadCard(
                  lead: lead,
                  projects: _projectLine(lead),
                  onTap: () => _openLead(lead),
                  actions: AdminWriteBar(
                    forManager: true,
                    forStaff: true,
                    onEdit: () => editGroupLead(context, lead),
                    convertLabel: 'Convert to task',
                    onConvert: !lead.converted &&
                            (admin || !signedInManager(context))
                        ? () => convertGroupLead(context, lead)
                        : null,
                    onDelete: admin ? () => deleteGroupLead(context, lead) : null,
                  ),
                );
              }, childCount: leads.length * 2 - 1),
            ),
          ),
      ],
      ),
    );
  }
}

class _LeadFilter {
  const _LeadFilter({
    required this.status,
    required this.conversion,
    required this.project,
    required this.user,
    required this.from,
    required this.to,
  });

  final String status;
  final String conversion;
  final String project;
  final String user;
  final DateTime? from;
  final DateTime? to;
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
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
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

class _LeadCard extends StatelessWidget {
  const _LeadCard({
    required this.lead,
    required this.projects,
    required this.onTap,
    this.actions,
  });

  final GroupLead lead;
  final String projects;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(lead.status, colors);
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
                    Text(
                      lead.name.isEmpty ? 'Lead' : lead.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lead.sourceShort,
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _Pill(label: lead.statusLabel, tone: tone),
              if (lead.converted) ...[
                const SizedBox(width: 6),
                _Pill(label: 'Task', tone: colors.primary),
              ],
            ],
          ),
          if (lead.phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            ConnectsPhone(
              lead.phone,
              style: const TextStyle(fontSize: 13),
            ),
          ],
          if (lead.email.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              lead.email,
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
                  projects,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                lead.budgetLabel,
                style: TextStyle(fontSize: 12, color: colors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            lead.assignee.trim().isEmpty
                ? 'Unassigned'
                : 'Assigned: ${lead.assignee}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _LeadDetail extends StatelessWidget {
  const _LeadDetail({
    required this.lead,
    required this.projects,
    required this.scrollController,
  });

  final GroupLead lead;
  final String projects;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(lead.status, colors);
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
                  lead.name.isEmpty ? 'Lead' : lead.name,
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
              _Pill(label: lead.statusLabel, tone: tone),
              if (lead.source.isNotEmpty)
                _Pill(label: lead.sourceLabel, tone: colors.textSecondary),
              if (lead.converted) _Pill(label: 'Task', tone: colors.primary),
            ],
          ),
          const _Section('Contact information'),
          _Fact('Phone', _orDash(lead.phone), dial: lead.phone.isNotEmpty),
          _Fact('Email', _orDash(lead.email)),
          _Fact('Address', _orDash(lead.address)),
          const _Section('Property requirements'),
          _Fact('Type', lead.typeLabel),
          _Fact('BHK', lead.bhkLabel),
          _Fact('Budget', lead.budgetDetail),
          _Fact('Projects', projects),
          if (lead.location.isNotEmpty)
            _Fact('Preferred location', lead.location),
          const _Section('Timeline'),
          _Fact('Follow-up date', _written(lead.followUp)),
          _Fact('Created', _written(lead.createdAt)),
          _Fact('Last updated', _written(lead.updatedAt)),
          const _Section('Assignment'),
          _Fact(
            'Assigned to',
            lead.assignee.trim().isEmpty ? 'Unassigned' : lead.assignee,
          ),
          _Fact('Created by', _orDash(lead.createdBy)),
          if (lead.description.isNotEmpty) ...[
            const _Section('Description'),
            Text(
              lead.description,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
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

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.dial = false});

  final String label;
  final String value;
  final bool dial;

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
          dial
              ? ConnectsPhone(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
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
    required this.conversion,
    required this.project,
    required this.user,
    required this.from,
    required this.to,
    required this.projects,
    required this.users,
  });

  final String status;
  final String conversion;
  final String project;
  final String user;
  final DateTime? from;
  final DateTime? to;
  final List<GroupProject> projects;
  final List<({String id, String name})> users;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _conversion = widget.conversion;
  late String _project = widget.project;
  late String _user = widget.user;
  late DateTime? _from = widget.from;
  late DateTime? _to = widget.to;

  @override
  Widget build(BuildContext context) {
    final projectName = _project == 'all'
        ? 'All projects'
        : widget.projects
              .where((project) => '${project.id}' == _project)
              .map((project) => project.name)
              .firstOrNull ??
            'Project';
    final userName = _user == 'all'
        ? 'All users'
        : widget.users
              .where((person) => person.id == _user)
              .map((person) => person.name)
              .firstOrNull ??
            'User';
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(
        context,
        _LeadFilter(
          status: _status,
          conversion: _conversion,
          project: _project,
          user: _user,
          from: _from,
          to: _to,
        ),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('New', 'new'),
            FilterOption('Hot', 'hot'),
            FilterOption('Warm', 'warm'),
            FilterOption('Cold', 'cold'),
            FilterOption('Not Interested', 'not_interested'),
            FilterOption('Reminder', 'reminder'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        ConnectsChoiceGroup(
          label: 'Leads',
          selected: _conversion,
          options: const [
            FilterOption('All leads', 'all'),
            FilterOption('Converted to task', 'converted'),
            FilterOption('Not converted', 'not_converted'),
          ],
          onChanged: (value) => setState(() => _conversion = value),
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
            label: 'User',
            value: userName,
            options: [
              'All users',
              for (final person in widget.users) person.name,
            ],
            onChanged: (value) {
              setState(() {
                if (value == 'All users') {
                  _user = 'all';
                } else {
                  _user = widget.users
                      .firstWhere((person) => person.name == value)
                      .id;
                }
              });
            },
          ),
        ),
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

String _statusName(String status) {
  return const {
        'all': 'All status',
        'new': 'New',
        'hot': 'Hot',
        'warm': 'Warm',
        'cold': 'Cold',
        'not_interested': 'Not Interested',
        'reminder': 'Reminder',
      }[status] ??
      'All status';
}

String? _rangeName(DateTime? from, DateTime? to) {
  if (from == null && to == null) return null;
  if (from != null && to != null && !_sameDay(from, to)) {
    return '${_dayName(from)} – ${_dayName(to)}';
  }
  return _dayName(from ?? to!);
}

String _dayName(DateTime value) {
  final local = value.toLocal();
  return '${monthShort[local.month - 1]} ${local.day}';
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _written(DateTime? value) {
  if (value == null) return '-';
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  return '${monthShort[local.month - 1]} $day, ${local.year}';
}

String _orDash(String value) => value.trim().isEmpty ? '-' : value;

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'new' => colors.success,
    'hot' => colors.danger,
    'warm' => colors.warning,
    'cold' => colors.primary,
    'reminder' => colors.caution,
    _ => colors.textSecondary,
  };
}
