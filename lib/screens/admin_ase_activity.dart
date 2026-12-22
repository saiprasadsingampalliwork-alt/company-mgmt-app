import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// ASE Technologies activity log. Filters stay on the device; refresh reads again.
class AdminAseActivity extends StatefulWidget {
  const AdminAseActivity({
    super.key,
    required this.entries,
    this.people,
    this.loadEntries,
  });

  final List<AseActivity> entries;

  /// When set, the log can be narrowed to one person. ASE and Group leave
  /// this empty.
  final List<AdminPerson>? people;
  final Future<List<AseActivity>> Function()? loadEntries;

  @override
  State<AdminAseActivity> createState() => _AdminAseActivityState();
}

class _AdminAseActivityState extends State<AdminAseActivity> {
  final _search = TextEditingController();
  late List<AseActivity> _entries = widget.entries;
  int? _userId;
  String _module = 'all';
  String _action = 'all';
  String _tab = 'all';
  DateTime? _from;
  DateTime? _to;
  bool _refreshing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<String> get _actions {
    final names = <String>{
      for (final entry in _entries)
        if (entry.action.isNotEmpty) entry.action,
    }.toList()..sort();
    return names;
  }

  List<({int id, String name})> get _staff {
    if (widget.people == null) return const [];
    final names = <int, String>{
      for (final person in widget.people!)
        if (person.recordId != null) person.recordId!: person.name,
    };
    final rows = <({int id, String name})>[];
    final seen = <int>{};
    for (final entry in _entries) {
      final id = entry.userId;
      if (id == null || !seen.add(id)) continue;
      final name = names[id] ?? entry.userName;
      if (name.isEmpty) continue;
      rows.add((id: id, name: name));
    }
    rows.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return rows;
  }

  List<AseActivity> get _filtered {
    final search = _search.text.trim().toLowerCase();
    return _entries.where((entry) {
      if (search.isNotEmpty) {
        final haystack = '${entry.userName} ${entry.details}'.toLowerCase();
        if (!haystack.contains(search)) return false;
      }
      if (_userId != null && entry.userId != _userId) return false;
      if (_module != 'all' && entry.module != _module) return false;
      if (_action != 'all' && entry.action != _action) return false;
      final at = entry.at?.toLocal();
      if (_from != null || _to != null) {
        if (at == null) return false;
        final day = DateTime(at.year, at.month, at.day);
        if (_from != null &&
            day.isBefore(DateTime(_from!.year, _from!.month, _from!.day))) {
          return false;
        }
        if (_to != null &&
            day.isAfter(DateTime(_to!.year, _to!.month, _to!.day))) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<AseActivity> _of(String module) {
    const known = {'leads', 'customers', 'tasks', 'leaves'};
    return _filtered.where((entry) {
      if (module == 'other') return !known.contains(entry.module);
      return entry.module == module;
    }).toList();
  }

  List<AseActivity> get _visible {
    if (_tab == 'all') return _filtered;
    return _of(_tab);
  }

  String _filterLabel() {
    final staff = _staff.where((person) => person.id == _userId);
    final parts = <String>[
      if (widget.people != null) staff.isEmpty ? 'All users' : staff.first.name,
      _module == 'all' ? 'All modules' : _moduleName(_module),
      _action == 'all' ? 'All actions' : _action,
    ];
    final range = _rangeName(_from, _to);
    if (range != null) parts.add(range);
    return parts.join(' · ');
  }

  bool get _filtersOn =>
      _userId != null ||
      _module != 'all' ||
      _action != 'all' ||
      _from != null ||
      _to != null;

  Future<void> _openFilters() async {
    final next = await showModalBottomSheet<_ActivityQuery>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        showStaff: widget.people != null,
        staff: _staff,
        userId: _userId,
        module: _module,
        action: _action,
        actions: _actions,
        from: _from,
        to: _to,
      ),
    );
    if (next == null || !mounted) return;
    setState(() {
      _userId = next.userId;
      _module = next.module;
      _action = next.action;
      _from = next.from;
      _to = next.to;
    });
  }

  Future<void> _refresh() async {
    final load = widget.loadEntries;
    if (load == null || _refreshing) return;
    setState(() => _refreshing = true);
    try {
      final entries = await load();
      if (!mounted) return;
      setState(() => _entries = entries);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final filtered = _filtered;
    final visible = _visible;
    final counts = {
      'all': filtered.length,
      'leads': _of('leads').length,
      'customers': _of('customers').length,
      'tasks': _of('tasks').length,
      'leaves': _of('leaves').length,
      'other': _of('other').length,
    };
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ConnectsSearchField(
                hint: 'Search by name or details...',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ConnectsFilterBar(
                label: _filterLabel(),
                active: _filtersOn,
                onTap: _openFilters,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Showing ${filtered.length} of ${_entries.length} activities',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    visualDensity: VisualDensity.compact,
                    onPressed: _refreshing ? null : _refresh,
                    icon: _refreshing
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.textSecondary,
                            ),
                          )
                        : Icon(
                            Icons.refresh,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConnectsCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    for (var index = 0; index < _tabs.length; index += 2)
                      Row(
                        children: [
                          Expanded(
                            child: _CountChip(
                              label: _tabs[index].$2,
                              count: counts[_tabs[index].$1] ?? 0,
                              selected: _tab == _tabs[index].$1,
                              onTap: () =>
                                  setState(() => _tab = _tabs[index].$1),
                            ),
                          ),
                          Expanded(
                            child: _CountChip(
                              label: _tabs[index + 1].$2,
                              count: counts[_tabs[index + 1].$1] ?? 0,
                              selected: _tab == _tabs[index + 1].$1,
                              onTap: () =>
                                  setState(() => _tab = _tabs[index + 1].$1),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _tab == 'all'
                    ? 'All Activities'
                    : '${_moduleName(_tab)} Activities',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
        if (visible.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Center(
                  child: Text(
                    'No activities found',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index.isOdd) return const SizedBox(height: 8);
                return _ActivityCard(entry: visible[index ~/ 2]);
              }, childCount: visible.length * 2 - 1),
            ),
          ),
      ],
    );
  }
}

const _tabs = [
  ('all', 'All'),
  ('leads', 'Leads'),
  ('customers', 'Customers'),
  ('tasks', 'Tasks'),
  ('leaves', 'Leaves'),
  ('other', 'Other'),
];

String _moduleName(String module) {
  if (module == 'other') return 'Other';
  if (module.isEmpty) return 'Activity';
  return '${module[0].toUpperCase()}${module.substring(1)}';
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.08)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '$label ($count)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? colors.primary : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.entry});

  final AseActivity entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final at = entry.at?.toLocal();
    return ConnectsCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.soften(colors.primary),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _moduleIcon(entry.module),
              size: 16,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      color: colors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: entry.userName.isEmpty
                            ? 'Someone'
                            : entry.userName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (entry.action.isNotEmpty)
                        TextSpan(
                          text: ' ${entry.action} ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _actionColor(entry.action, colors),
                          ),
                        ),
                      if (entry.details.isNotEmpty)
                        TextSpan(text: entry.details),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (at != null)
                            Text(
                              _ago(at),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textMuted,
                              ),
                            ),
                          if (at != null)
                            Text(
                              _stamp(at),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (entry.module.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.raised,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Text(
                            _moduleName(entry.module),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

IconData _moduleIcon(String module) {
  return switch (module) {
    'leads' => Icons.person_outline,
    'customers' => Icons.smartphone_outlined,
    'tasks' => Icons.assignment_outlined,
    'leaves' => Icons.edit_outlined,
    'projects' => Icons.apartment_outlined,
    'users' => Icons.groups_outlined,
    _ => Icons.receipt_long_outlined,
  };
}

Color _actionColor(String action, ConnectsColors colors) {
  return switch (action) {
    'created' || 'approved' || 'converted' => colors.success,
    'updated' => colors.primary,
    'rejected' || 'deleted' => colors.danger,
    _ => colors.textSecondary,
  };
}

String _ago(DateTime value) {
  final delta = DateTime.now().difference(value);
  if (delta.inDays >= 1) {
    return '${delta.inDays} day${delta.inDays == 1 ? '' : 's'} ago';
  }
  if (delta.inHours >= 1) {
    return '${delta.inHours} hour${delta.inHours == 1 ? '' : 's'} ago';
  }
  if (delta.inMinutes >= 1) {
    return '${delta.inMinutes} minute${delta.inMinutes == 1 ? '' : 's'} ago';
  }
  return 'Just now';
}

String? _rangeName(DateTime? from, DateTime? to) {
  if (from == null && to == null) return null;
  final start = from ?? to!;
  final end = to ?? from!;
  if (start.year == end.year &&
      start.month == end.month &&
      start.day == end.day) {
    return '${monthShort[start.month - 1]} ${start.day}';
  }
  return '${monthShort[start.month - 1]} ${start.day} – ${monthShort[end.month - 1]} ${end.day}';
}

String _stamp(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '${monthShort[value.month - 1]} $day, ${value.year} $hour:$minute';
}

class _ActivityQuery {
  const _ActivityQuery({
    required this.userId,
    required this.module,
    required this.action,
    this.from,
    this.to,
  });

  final int? userId;
  final String module;
  final String action;
  final DateTime? from;
  final DateTime? to;
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.showStaff,
    required this.staff,
    required this.userId,
    required this.module,
    required this.action,
    required this.actions,
    required this.from,
    required this.to,
  });

  final bool showStaff;
  final List<({int id, String name})> staff;
  final int? userId;
  final String module;
  final String action;
  final List<String> actions;
  final DateTime? from;
  final DateTime? to;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late int? _userId = widget.userId;
  late String _module = widget.module;
  late String _action = widget.action;
  late DateTime? _from = widget.from;
  late DateTime? _to = widget.to;

  String get _staffName {
    final match = widget.staff.where((person) => person.id == _userId);
    return match.isEmpty ? '' : match.first.name;
  }

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () {
        Navigator.pop(
          context,
          _ActivityQuery(
            userId: _userId,
            module: _module,
            action: _action,
            from: _from,
            to: _to,
          ),
        );
      },
      children: [
        if (widget.showStaff) ...[
          ConnectsSelectField(
            label: 'Staff',
            value: _staffName,
            placeholder: 'All users',
            options: [
              'All users',
              for (final person in widget.staff) person.name,
            ],
            onChanged: (name) {
              if (name == 'All users') {
                setState(() => _userId = null);
                return;
              }
              final match = widget.staff.where((person) => person.name == name);
              setState(() => _userId = match.isEmpty ? null : match.first.id);
            },
          ),
          const SizedBox(height: 14),
        ],
        ConnectsChoiceGroup(
          label: 'Module',
          selected: _module,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('Leads', 'leads'),
            FilterOption('Customers', 'customers'),
            FilterOption('Tasks', 'tasks'),
            FilterOption('Leaves', 'leaves'),
            FilterOption('Projects', 'projects'),
            FilterOption('Users', 'users'),
          ],
          onChanged: (value) => setState(() => _module = value),
        ),
        ConnectsChoiceGroup(
          label: 'Action',
          selected: _action,
          options: [
            const FilterOption('All', 'all'),
            for (final action in widget.actions) FilterOption(action, action),
          ],
          onChanged: (value) => setState(() => _action = value),
        ),
        _DateRange(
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

class _DateRange extends StatelessWidget {
  const _DateRange({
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
    final label = !chosen
        ? 'Select dates'
        : from != null && to != null
        ? '${monthShort[from!.month - 1]} ${from!.day} – ${monthShort[to!.month - 1]} ${to!.day}, ${to!.year}'
        : 'Select dates';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date range',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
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
              final now = DateTime.now();
              final start = from ?? now;
              final end = to ?? start;
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035, 12, 31),
                initialDateRange: DateTimeRange(
                  start: DateTime(start.year, start.month, start.day),
                  end: DateTime(end.year, end.month, end.day),
                ),
                currentDate: now,
                helpText: 'Select dates',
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
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: chosen ? colors.textPrimary : colors.textMuted,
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
