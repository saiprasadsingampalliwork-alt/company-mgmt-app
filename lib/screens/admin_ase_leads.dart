import 'dart:async';

import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// ASE Technologies lead book. The next page loads when the list reaches the bottom.
class AdminAseLeads extends StatefulWidget {
  const AdminAseLeads({
    super.key,
    required this.leads,
    required this.total,
    this.fresh = 0,
    this.demos = 0,
    this.presentations = 0,
    this.quotations = 0,
    this.loadPage,
    this.loadCounts,
    this.loadCreators,
    this.loadNotes,
  });

  final List<AseLead> leads;
  final int total;
  final int fresh;
  final int demos;
  final int presentations;
  final int quotations;
  final Future<AseLeadPage> Function(AseLeadQuery query)? loadPage;
  final Future<AseLeadCounts> Function(AseLeadQuery query)? loadCounts;
  final Future<List<AseLeadCreator>> Function()? loadCreators;
  final Future<List<AseNote>> Function(int id)? loadNotes;

  @override
  State<AdminAseLeads> createState() => _AdminAseLeadsState();
}

class _AdminAseLeadsState extends State<AdminAseLeads> {
  final _search = TextEditingController();
  Timer? _searchTimer;
  late List<AseLead> _leads = widget.leads;
  late int _total = widget.total;
  late AseLeadCounts _counts = AseLeadCounts(
    fresh: widget.fresh,
    demos: widget.demos,
    presentations: widget.presentations,
    quotations: widget.quotations,
  );
  AseLeadQuery _query = const AseLeadQuery();
  List<AseLeadCreator> _creators = const [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();
    _hasMore = widget.leads.length < widget.total;
    final loadCreators = widget.loadCreators;
    if (loadCreators != null) {
      loadCreators()
          .then((creators) {
            if (mounted) setState(() => _creators = creators);
          })
          .catchError((_) {});
    }
  }

  @override
  void didUpdateWidget(covariant AdminAseLeads oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.leads, widget.leads)) return;
    _leads = widget.leads;
    _total = widget.total;
    _page = 1;
    _hasMore = widget.leads.length < widget.total;
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  String _filterLabel() {
    const statuses = {
      'all': 'All status',
      'new': 'New',
      'demo_done': 'Demo Done',
      'presentation': 'Presentation',
      'quotation': 'Quotation',
      'custom': 'Custom',
    };
    const priorities = {
      'all': 'All priority',
      'low': 'Low',
      'medium': 'Medium',
      'high': 'High',
      'urgent': 'Urgent',
    };
    final parts = <String>[
      statuses[_query.status] ?? 'All status',
      priorities[_query.priority] ?? 'All priority',
      _industryName(_query.industry),
    ];
    if (_query.createdBy != 'all') parts.add(_creatorName(_query.createdBy));
    final range = _rangeName(_query.from, _query.to);
    if (range != null) parts.add(range);
    return parts.join(' · ');
  }

  String _industryName(String industry) {
    if (industry == 'all') return 'All industries';
    return _industries[industry] ?? industry;
  }

  String _creatorName(String id) {
    for (final creator in _creators) {
      if ('${creator.id}' == id && creator.name.isNotEmpty) return creator.name;
    }
    return 'Converted by';
  }

  int get _filterCount {
    var count = 0;
    if (_query.status != 'all') count += 1;
    if (_query.priority != 'all') count += 1;
    if (_query.industry != 'all') count += 1;
    if (_query.createdBy != 'all') count += 1;
    if (_query.from != null || _query.to != null) count += 1;
    return count;
  }

  Future<void> _apply(AseLeadQuery query, {bool refreshStats = true}) async {
    final next = query.copyWith(page: 1, search: _search.text);
    setState(() => _query = next);
    final load = widget.loadPage;
    if (load == null) {
      final matched = widget.leads
          .where((lead) => _matches(lead, next))
          .toList();
      setState(() {
        _leads = matched;
        _total = matched.length;
        _hasMore = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final page = await load(next);
      AseLeadCounts? counts;
      if (refreshStats) counts = await widget.loadCounts?.call(next);
      if (!mounted) return;
      setState(() {
        _leads = page.leads;
        _total = page.total;
        _page = 1;
        _hasMore = page.leads.length < page.total;
        if (counts != null) _counts = counts;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      final matched = widget.leads
          .where((lead) => _matches(lead, next))
          .toList();
      setState(() {
        _leads = matched;
        _total = matched.length;
        _hasMore = false;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    final load = widget.loadPage;
    if (load == null || _loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final page = await load(_query.copyWith(page: _page + 1));
      if (!mounted) return;
      final seen = _leads.map((lead) => lead.id).toSet();
      setState(() {
        _leads = [
          ..._leads,
          for (final lead in page.leads)
            if (seen.add(lead.id)) lead,
        ];
        _total = page.total;
        _page += 1;
        _hasMore = page.leads.isNotEmpty && _leads.length < page.total;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<AseLeadQuery>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(query: _query, creators: _creators),
    );
    if (picked == null || !mounted) return;
    await _apply(picked);
  }

  void _selectStatus(String status) {
    if (status == 'all') {
      if (_query.status == 'all') return;
      _apply(_query.copyWith(status: 'all'), refreshStats: false);
      return;
    }
    _apply(
      _query.copyWith(status: _query.status == status ? 'all' : status),
      refreshStats: false,
    );
  }

  void _openLead(AseLead lead) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) =>
          _LeadDetail(lead: lead, loadNotes: widget.loadNotes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = _filterCount > 0;
    final admin = adminCanWrite(context);
    return AdminCreateFab(
      label: 'Add lead',
      forManager: true,
      forStaff: true,
      onPressed: () => editAseLead(context),
      importLabel: 'Import leads',
      onImport: () => importAseLeads(context),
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
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Leads',
                  value: '$_total',
                  valueColor: colors.primary,
                  onTap: () => _selectStatus('all'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Stat(
                  label: 'New',
                  value: '${_counts.fresh}',
                  valueColor: colors.success,
                  selected: _query.status == 'new',
                  onTap: () => _selectStatus('new'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Stat(
                  label: 'Demo',
                  value: '${_counts.demos}',
                  valueColor: const Color(0xFF4F46E5),
                  selected: _query.status == 'demo_done',
                  onTap: () => _selectStatus('demo_done'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Stat(
                  label: 'Present',
                  value: '${_counts.presentations}',
                  valueColor: colors.warning,
                  selected: _query.status == 'presentation',
                  onTap: () => _selectStatus('presentation'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Stat(
                  label: 'Quote',
                  value: '${_counts.quotations}',
                  valueColor: const Color(0xFF7C3AED),
                  selected: _query.status == 'quotation',
                  onTap: () => _selectStatus('quotation'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConnectsSearchField(
            hint: 'Search by name, company, service...',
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
                  'Lead List',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                _total == 1 ? '1 lead' : '$_total leads',
                style: TextStyle(fontSize: 13, color: colors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_leads.isEmpty)
            const ConnectsCard(
              child: Center(
                child: Text(
                  'No leads found',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            )
          else
            for (final lead in _leads) ...[
              _LeadCard(
                lead: lead,
                onTap: () => _openLead(lead),
                actions: AdminWriteBar(
                  forManager: true,
                  forStaff: true,
                  onEdit: () => editAseLead(context, lead),
                  onDelete: admin ? () => deleteAseLead(context, lead) : null,
                ),
              ),
              const SizedBox(height: 8),
            ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}

bool _matches(AseLead lead, AseLeadQuery query) {
  final search = query.search.trim().toLowerCase();
  if (search.isNotEmpty) {
    final haystack = [
      lead.company,
      lead.contact,
      lead.phone,
      ...lead.services,
    ].join(' ').toLowerCase();
    if (!haystack.contains(search)) return false;
  }
  if (query.status != 'all' && lead.status != query.status) return false;
  if (query.priority != 'all' && lead.priority != query.priority) return false;
  if (query.industry != 'all' && lead.industry != query.industry) return false;
  if (query.createdBy != 'all' &&
      lead.createdById?.toString() != query.createdBy) {
    return false;
  }
  final created = lead.createdAt?.toLocal();
  if (query.from != null &&
      created != null &&
      _beforeDay(created, query.from!)) {
    return false;
  }
  if (query.to != null && created != null && _beforeDay(query.to!, created)) {
    return false;
  }
  return true;
}

bool _beforeDay(DateTime value, DateTime day) {
  final local = value.toLocal();
  final left = DateTime(local.year, local.month, local.day);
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

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.onTap, this.actions});

  final AseLead lead;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(lead.status);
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              lead.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _Pill(label: lead.statusLabel, color: tone),
                        ],
                      ),
                      if (_showContact(lead))
                        Text(
                          lead.contact,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (lead.phone.isNotEmpty) ...[
                            Icon(
                              Icons.phone_outlined,
                              size: 13,
                              color: colors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: ConnectsPhone(
                                lead.phone,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                          if (lead.priority.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _Pill(
                              label: lead.priorityLabel,
                              color: _priorityTone(lead.priority, colors),
                              dot: false,
                            ),
                          ],
                        ],
                      ),
                      if (lead.services.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          lead.services.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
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

bool _showContact(AseLead lead) {
  final contact = lead.contact.trim().toLowerCase();
  if (contact.isEmpty) return false;
  return contact != lead.company.trim().toLowerCase();
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.dot = true});

  final String label;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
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
    );
  }
}

Color _statusTone(String status) {
  return switch (status) {
    'new' => const Color(0xFF2563EB),
    'demo_done' => const Color(0xFF16A34A),
    'presentation' => const Color(0xFF7C3AED),
    'quotation' => const Color(0xFFCA8A04),
    'custom' => const Color(0xFFEA580C),
    _ => const Color(0xFF64748B),
  };
}

Color _priorityTone(String priority, ConnectsColors colors) {
  return switch (priority) {
    'urgent' => colors.danger,
    'high' => colors.warning,
    'medium' => const Color(0xFFCA8A04),
    _ => colors.textSecondary,
  };
}

class _LeadDetail extends StatefulWidget {
  const _LeadDetail({required this.lead, this.loadNotes});

  final AseLead lead;
  final Future<List<AseNote>> Function(int id)? loadNotes;

  @override
  State<_LeadDetail> createState() => _LeadDetailState();
}

class _LeadDetailState extends State<_LeadDetail> {
  List<AseNote> _notes = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final load = widget.loadNotes;
    if (load == null) {
      _loading = false;
      return;
    }
    load(widget.lead.id)
        .then((notes) {
          if (mounted) {
            setState(() {
              _notes = notes;
              _loading = false;
            });
          }
        })
        .catchError((_) {
          if (mounted) setState(() => _loading = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lead = widget.lead;
    final tone = _statusTone(lead.status);
    final facts = _facts(lead);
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
                      _initials(lead.title),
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
                          lead.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        if (_showContact(lead))
                          Text(
                            lead.contact,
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
                  _Pill(label: lead.statusLabel, color: tone),
                  if (lead.priority.isNotEmpty)
                    _Pill(
                      label: lead.priorityLabel,
                      color: _priorityTone(lead.priority, colors),
                      dot: false,
                    ),
                  if (lead.industry.isNotEmpty)
                    _Pill(
                      label: _industryName(lead.industry),
                      color: colors.textSecondary,
                      dot: false,
                    ),
                ],
              ),
              if (lead.phone.isNotEmpty ||
                  lead.email.isNotEmpty ||
                  lead.website.isNotEmpty) ...[
                const SizedBox(height: 16),
                if (lead.phone.isNotEmpty)
                  _ContactLine(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: lead.phone,
                    dial: true,
                  ),
                if (lead.email.isNotEmpty)
                  _ContactLine(
                    icon: Icons.mail_outline,
                    label: 'Email',
                    value: lead.email,
                  ),
                if (lead.website.isNotEmpty)
                  _ContactLine(
                    icon: Icons.language,
                    label: 'Website',
                    value: lead.website,
                  ),
              ],
              if (facts.isNotEmpty) ...[
                const SizedBox(height: 8),
                const _SectionLabel('Details'),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.raised,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (var index = 0; index < facts.length; index++) ...[
                        if (index > 0) Divider(height: 1, color: colors.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 118,
                                child: Text(
                                  facts[index].$1,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  facts[index].$2,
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
                ),
              ],
              if (lead.services.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Services'),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final service in lead.services)
                      _Pill(label: service, color: colors.primary, dot: false),
                  ],
                ),
              ],
              if (lead.goals.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Marketing goals'),
                _NoteBox(text: lead.goals),
              ],
              if (lead.notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Notes'),
                _NoteBox(text: lead.notes),
              ],
              if (_loading || _notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SectionLabel('Note history'),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  for (final note in _notes) ...[
                    _NoteBox(
                      text: note.content,
                      caption: [
                        note.author,
                        if (note.at != null) _when(note.at!),
                      ].where((part) => part.isNotEmpty).join(' · '),
                    ),
                    const SizedBox(height: 8),
                  ],
              ] else if (lead.notes.isEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'No notes yet.',
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ],
            ],
          ),
        );
      },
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

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.label,
    required this.value,
    this.dial = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool dial;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({required this.text, this.caption = ''});

  final String text;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.soften(colors.caution, 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: const TextStyle(fontSize: 14, height: 1.35)),
            if (caption.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                caption,
                style: TextStyle(fontSize: 12, color: colors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

List<(String, String)> _facts(AseLead lead) {
  final followUp = lead.followUp;
  final flags = [
    if (lead.hasWebsite) 'Website',
    if (lead.hasSocial) 'Social media',
  ].join(', ');
  return [
    ('Source', _words(lead.source)),
    ('Assigned', lead.assignee),
    ('Created by', lead.createdBy),
    ('Follow-up', followUp == null ? '' : _dayName(followUp)),
    ('Budget', lead.budget),
    ('Project value', lead.projectValue),
    ('Retainer', lead.retainer.isEmpty ? '' : '${lead.retainer}/mo'),
    ('Company size', lead.companySize),
    ('Revenue', lead.revenue),
    ('SEO agency', lead.seoAgency),
    ('Online', flags),
  ].where((row) => row.$2.isNotEmpty).toList();
}

String _words(String value) {
  final words = value.replaceAll('_', ' ').trim();
  if (words.isEmpty) return '';
  return '${words[0].toUpperCase()}${words.substring(1)}';
}

String _initials(String name) {
  final parts = name
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2);
  final letters = parts.map((part) => part[0].toUpperCase()).join();
  return letters.isEmpty ? 'L' : letters;
}

String _when(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour >= 12 ? 'PM' : 'AM';
  return '${monthShort[local.month - 1]} ${local.day}, $hour:$minute $suffix';
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.query, required this.creators});

  final AseLeadQuery query;
  final List<AseLeadCreator> creators;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.query.status;
  late String _priority = widget.query.priority;
  late String _industry = widget.query.industry;
  late String _createdBy = widget.query.createdBy;
  late DateTime? _from = widget.query.from;
  late DateTime? _to = widget.query.to;

  @override
  Widget build(BuildContext context) {
    final creatorLabels = <String, String>{'All converters': 'all'};
    for (final creator in widget.creators) {
      if (creator.name.isEmpty) continue;
      creatorLabels[creator.name] = '${creator.id}';
    }
    final creatorLabel = creatorLabels.entries
        .where((entry) => entry.value == _createdBy)
        .map((entry) => entry.key)
        .firstOrNull;
    final industryLabel = _industry == 'all'
        ? 'All industries'
        : _industries[_industry] ?? _industry;
    return ConnectsFilterSheet(
      onApply: () {
        Navigator.pop(
          context,
          AseLeadQuery(
            status: _status,
            priority: _priority,
            industry: _industry,
            createdBy: _createdBy,
            from: _from,
            to: _to,
          ),
        );
      },
      children: [
        ConnectsChoiceGroup(
          label: 'Lead status',
          selected: _status,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('New', 'new'),
            FilterOption('Demo Done', 'demo_done'),
            FilterOption('Presentation', 'presentation'),
            FilterOption('Quotation', 'quotation'),
            FilterOption('Custom', 'custom'),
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
        const SizedBox(height: 8),
        ConnectsSelectField(
          label: 'Industry',
          value: industryLabel,
          options: ['All industries', ..._industries.values],
          onChanged: (value) {
            final match = _industries.entries
                .where((entry) => entry.value == value)
                .map((entry) => entry.key)
                .firstOrNull;
            setState(() => _industry = match ?? 'all');
          },
        ),
        if (widget.creators.isNotEmpty) ...[
          const SizedBox(height: 8),
          ConnectsSelectField(
            label: 'Converted by',
            value: creatorLabel ?? 'All converters',
            options: creatorLabels.keys.toList(),
            onChanged: (value) =>
                setState(() => _createdBy = creatorLabels[value] ?? 'all'),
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

const _industries = {
  'technology': 'Technology',
  'healthcare': 'Healthcare',
  'finance': 'Finance',
  'retail': 'Retail & E-commerce',
  'real_estate': 'Real Estate',
  'education': 'Education',
  'hospitality': 'Hospitality & Tourism',
  'manufacturing': 'Manufacturing',
  'professional_services': 'Professional Services',
  'non_profit': 'Non-Profit',
  'automotive': 'Automotive',
  'food_beverage': 'Food & Beverage',
  'fashion': 'Fashion & Beauty',
  'sports_fitness': 'Sports & Fitness',
  'entertainment': 'Entertainment & Media',
  'other': 'Other',
};

String _industryName(String industry) => _industries[industry] ?? industry;
