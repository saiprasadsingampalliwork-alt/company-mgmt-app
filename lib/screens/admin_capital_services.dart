import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Eswari Capital services. The book is already loaded, and filters stay on the device.
class AdminCapitalServices extends StatefulWidget {
  const AdminCapitalServices({
    super.key,
    required this.services,
    this.people = const [],
  });

  final List<CapitalService> services;
  final List<AdminPerson> people;

  @override
  State<AdminCapitalServices> createState() => _AdminCapitalServicesState();
}

class _AdminCapitalServicesState extends State<AdminCapitalServices> {
  final _search = TextEditingController();
  String _category = 'all';
  String _type = 'all';
  String _status = 'all';
  String _assignee = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _category != 'all' ||
      _type != 'all' ||
      _status != 'all' ||
      _assignee != 'all';

  List<CapitalService> get _visible {
    final query = _search.text.trim().toLowerCase();
    return widget.services.where((service) {
      final named =
          query.isEmpty ||
          service.name.toLowerCase().contains(query) ||
          service.phone.toLowerCase().contains(query) ||
          service.email.toLowerCase().contains(query) ||
          service.businessName.toLowerCase().contains(query) ||
          service.pan.toLowerCase().contains(query);
      final category = _category == 'all' || service.category == _category;
      final type = _type == 'all' || service.type == _type;
      final status = _status == 'all' || service.status == _status;
      final assignee =
          _assignee == 'all' ||
          (_assignee == 'unassigned' && service.assignee.trim().isEmpty) ||
          service.assigneeId?.toString() == _assignee;
      return named && category && type && status && assignee;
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
    for (final service in widget.services) {
      final id = service.assigneeId?.toString();
      if (id == null || service.assignee.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: service.assignee));
    }
    choices.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return choices;
  }

  bool get _hasOther =>
      widget.services.any((service) => service.category == 'Other');

  String _filterLabel() {
    return [
      _categoryName(_category),
      _type == 'all' ? 'All types' : _typeLabel(_type),
      _statusName(_status),
      _assigneeName(_assignee),
    ].join(' · ');
  }

  String _typeLabel(String type) {
    for (final service in widget.services) {
      if (service.type == type) return service.typeLabel;
    }
    return _catalogLabel(type);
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
    final picked = await showModalBottomSheet<_ServiceFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        category: _category,
        type: _type,
        status: _status,
        assignee: _assignee,
        includeOther: _hasOther,
        types: _typeChoices(widget.services),
        assignees: _assigneeChoices,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _category = picked.category;
      _type = picked.type;
      _status = picked.status;
      _assignee = picked.assignee;
    });
  }

  Future<void> _openService(CapitalService service) {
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
            return _ServiceDetail(
              service: service,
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
    final services = _visible;
    final caption = services.length == 1
        ? '1 service'
        : '${services.length} services';
    return AdminCreateFab(
      label: 'Add service',
      onPressed: () => editCapitalService(context),
      importLabel: 'Import services',
      onImport: () => importCapitalServices(context),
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
                      'Service List',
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
        if (services.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Text(
                  widget.services.isEmpty
                      ? 'No services available'
                      : 'No services found',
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
                final service = services[index ~/ 2];
                return _ServiceCard(
                  service: service,
                  onTap: () => _openService(service),
                  actions: AdminWriteBar(
                    onEdit: () => editCapitalService(context, service),
                    onDelete: () => deleteCapitalService(context, service),
                  ),
                );
              }, childCount: services.length * 2 - 1),
            ),
          ),
      ],
      ),
    );
  }
}

class _ServiceFilter {
  const _ServiceFilter({
    required this.category,
    required this.type,
    required this.status,
    required this.assignee,
  });

  final String category;
  final String type;
  final String status;
  final String assignee;
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.onTap,
    this.actions,
  });

  final CapitalService service;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
                  service.name.isEmpty ? 'Unnamed service' : service.name,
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
                label: service.statusLabel,
                tone: _statusTone(service.status, colors),
              ),
            ],
          ),
          if (service.businessName.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              service.businessName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          ],
          if (service.phone.isNotEmpty) ...[
            const SizedBox(height: 2),
            ConnectsPhone(
              service.phone,
              style: const TextStyle(fontSize: 13),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  service.typeLabel.isEmpty ? 'Service' : service.typeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              _Pill(
                label: service.category,
                tone: _categoryTone(service.category, colors),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            service.assignee.trim().isEmpty
                ? 'Unassigned'
                : 'Assigned: ${service.assignee}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ServiceDetail extends StatelessWidget {
  const _ServiceDetail({required this.service, required this.scrollController});

  final CapitalService service;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final client = <(String, String)>[
      if (service.email.isNotEmpty) ('Email', service.email),
      if (service.businessName.isNotEmpty) ('Business', service.businessName),
      if (service.city.isNotEmpty) ('City', service.city),
    ];
    final about = <(String, String)>[
      if (service.financialYear.isNotEmpty)
        ('Financial year', service.financialYear),
      if (service.businessTypeLabel.isNotEmpty)
        ('Business type', service.businessTypeLabel),
    ];
    final registration = <(String, String)>[
      if (service.pan.isNotEmpty) ('PAN', service.pan),
      if (service.gstin.isNotEmpty) ('GSTIN', service.gstin),
      if (service.aadhaar.isNotEmpty) ('Aadhaar', service.aadhaar),
      if (service.incomeLabel.isNotEmpty) ('Income slab', service.incomeLabel),
      if (service.turnoverLabel.isNotEmpty) ('Turnover', service.turnoverLabel),
    ];
    final created = service.createdAt == null
        ? ''
        : formatFullDate(service.createdAt!.toLocal());
    final updated = service.updatedAt == null
        ? ''
        : formatFullDate(service.updatedAt!.toLocal());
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
                  service.name.isEmpty ? 'Unnamed service' : service.name,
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
          if (service.phone.isNotEmpty)
            ConnectsPhone(
              service.phone,
              style: const TextStyle(fontSize: 14),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill(
                label: service.statusLabel,
                tone: _statusTone(service.status, colors),
              ),
              _Pill(
                label: service.category,
                tone: _categoryTone(service.category, colors),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ServiceBanner(service: service, lines: about),
          if (client.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Panel(title: 'Client', rows: client),
          ],
          if (registration.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Panel(
              title: 'Registration',
              rows: registration,
              monoLabels: const {'PAN', 'GSTIN', 'Aadhaar'},
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  'Assigned to',
                  service.assignee.trim().isEmpty
                      ? 'Unassigned'
                      : service.assignee,
                ),
              ),
              if (service.createdBy.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(child: _Tile('Created by', service.createdBy)),
              ],
            ],
          ),
          if (created.isNotEmpty || updated.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (created.isNotEmpty)
                  Expanded(child: _Tile('Created', created)),
                if (created.isNotEmpty && updated.isNotEmpty)
                  const SizedBox(width: 8),
                if (updated.isNotEmpty)
                  Expanded(child: _Tile('Last updated', updated)),
              ],
            ),
          ],
          if (service.notes.isNotEmpty) ...[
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
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.raised,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Text(
                  service.notes,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ServiceBanner extends StatelessWidget {
  const _ServiceBanner({required this.service, required this.lines});

  final CapitalService service;
  final List<(String, String)> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _categoryTone(service.category, colors);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.28)),
      ),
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
                    'SERVICE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w700,
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    service.typeLabel.isEmpty ? 'Service' : service.typeLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final line in lines) ...[
                    const SizedBox(height: 8),
                    Text(
                      line.$1,
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      line.$2,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (service.fee != null) ...[
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'FEE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w700,
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _rupee(service.fee!),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.success,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.rows,
    this.monoLabels = const {},
  });

  final String title;
  final List<(String, String)> rows;
  final Set<String> monoLabels;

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
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: monoLabels.contains(row.$1) ? 'monospace' : null,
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

class _TypeChoice {
  const _TypeChoice(this.id, this.name, this.category);

  final String id;
  final String name;
  final String category;
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.category,
    required this.type,
    required this.status,
    required this.assignee,
    required this.includeOther,
    required this.types,
    required this.assignees,
  });

  final String category;
  final String type;
  final String status;
  final String assignee;
  final bool includeOther;
  final List<_TypeChoice> types;
  final List<({String id, String name})> assignees;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _category = widget.category;
  late String _type = widget.type;
  late String _status = widget.status;
  late String _assignee = widget.assignee;

  List<_TypeChoice> get _types => _category == 'all'
      ? widget.types
      : widget.types.where((type) => type.category == _category).toList();

  @override
  Widget build(BuildContext context) {
    final selectedType = _type == 'all'
        ? 'All service types'
        : _types
                  .where((type) => type.id == _type)
                  .map((type) => type.name)
                  .firstOrNull ??
              'All service types';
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
        _ServiceFilter(
          category: _category,
          type: _type,
          status: _status,
          assignee: _assignee,
        ),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Category',
          selected: _category,
          options: [
            const FilterOption('All categories', 'all'),
            const FilterOption('GST', 'GST'),
            const FilterOption('MSME', 'MSME'),
            const FilterOption('Income Tax', 'ITR'),
            if (widget.includeOther) const FilterOption('Other', 'Other'),
          ],
          onChanged: (value) => setState(() {
            _category = value;
            if (_type != 'all' && !_types.any((type) => type.id == _type)) {
              _type = 'all';
            }
          }),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Service type',
            value: selectedType,
            options: [
              'All service types',
              for (final type in _types) type.name,
            ],
            onChanged: (value) {
              setState(() {
                if (value == 'All service types') {
                  _type = 'all';
                  return;
                }
                _type = _types
                    .firstWhere(
                      (type) => type.name == value,
                      orElse: () => const _TypeChoice('all', '', ''),
                    )
                    .id;
              });
            },
          ),
        ),
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('Inquiry', 'inquiry'),
            FilterOption('Documents Pending', 'documents_pending'),
            FilterOption('In Progress', 'in_progress'),
            FilterOption('Completed', 'completed'),
            FilterOption('Rejected', 'rejected'),
          ],
          onChanged: (value) => setState(() => _status = value),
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

const _catalog = <_TypeChoice>[
  _TypeChoice('gst_registration', 'GST Registration (New)', 'GST'),
  _TypeChoice('gst_filing_monthly', 'GST Return Filing (Monthly)', 'GST'),
  _TypeChoice('gst_filing_quarterly', 'GST Return Filing (Quarterly)', 'GST'),
  _TypeChoice('gst_amendment', 'GST Amendment / Update', 'GST'),
  _TypeChoice('gst_cancellation', 'GST Cancellation', 'GST'),
  _TypeChoice('lut_filing', 'LUT Filing (Exports)', 'GST'),
  _TypeChoice('eway_bill', 'E-Way Bill Generation', 'GST'),
  _TypeChoice('gst_consultation', 'GST Consultation / Advisory', 'GST'),
  _TypeChoice('msme_registration', 'MSME / Udyam Registration', 'MSME'),
  _TypeChoice('msme_certificate', 'MSME Certificate Download', 'MSME'),
  _TypeChoice('msme_amendment', 'MSME Amendment', 'MSME'),
  _TypeChoice('itr_filing', 'Income Tax Filing', 'ITR'),
  _TypeChoice('itr_notice', 'Income Tax Notice', 'ITR'),
];

List<_TypeChoice> _typeChoices(List<CapitalService> services) {
  final seen = <String>{for (final type in _catalog) type.id};
  final extra = <_TypeChoice>[];
  for (final service in services) {
    if (service.type.isEmpty || !seen.add(service.type)) continue;
    extra.add(_TypeChoice(service.type, service.typeLabel, service.category));
  }
  extra.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return [..._catalog, ...extra];
}

String _catalogLabel(String type) {
  for (final choice in _catalog) {
    if (choice.id == type) return choice.name;
  }
  return type;
}

String _categoryName(String category) {
  return const {
        'all': 'All categories',
        'GST': 'GST',
        'MSME': 'MSME',
        'ITR': 'Income Tax',
        'Other': 'Other',
      }[category] ??
      'All categories';
}

String _statusName(String status) {
  return const {
        'all': 'All status',
        'inquiry': 'Inquiry',
        'documents_pending': 'Documents Pending',
        'in_progress': 'In Progress',
        'completed': 'Completed',
        'rejected': 'Rejected',
      }[status] ??
      'All status';
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'inquiry' => colors.primary,
    'documents_pending' => colors.caution,
    'in_progress' => colors.accent,
    'completed' => colors.success,
    'rejected' => colors.danger,
    _ => colors.textSecondary,
  };
}

Color _categoryTone(String category, ConnectsColors colors) {
  return switch (category) {
    'GST' => colors.warning,
    'MSME' => colors.success,
    'ITR' => colors.primary,
    _ => colors.textSecondary,
  };
}

String _rupee(num value) {
  final negative = value < 0;
  final absValue = value.abs();
  var whole = absValue.truncate();
  var fraction = ((absValue - whole) * 100).round();
  if (fraction == 100) {
    whole += 1;
    fraction = 0;
  }
  final digits = whole.toString();
  final grouped = StringBuffer();
  if (digits.length <= 3) {
    grouped.write(digits);
  } else {
    final head = digits.length - 3;
    final lead = head % 2;
    if (lead > 0) grouped.write(digits.substring(0, lead));
    for (var index = lead; index < head; index += 2) {
      if (grouped.isNotEmpty) grouped.write(',');
      grouped.write(digits.substring(index, index + 2));
    }
    if (grouped.isNotEmpty) grouped.write(',');
    grouped.write(digits.substring(head));
  }
  var text = grouped.toString();
  if (fraction > 0) {
    final decimals = fraction
        .toString()
        .padLeft(2, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    text = '$text.$decimals';
  }
  return '${negative ? '-' : ''}₹$text';
}
