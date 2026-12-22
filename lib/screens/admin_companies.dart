import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import 'admin_record_forms.dart';

/// Companies from `GET /auth/companies/`.
///
/// Eswari Group, ASE Technologies, and Eswari Capital stay on the live site,
/// so those three cannot be deleted from here.
class AdminCompanies extends StatefulWidget {
  const AdminCompanies({super.key, required this.companies});

  final List<AdminCompany> companies;

  @override
  State<AdminCompanies> createState() => _AdminCompaniesState();
}

class _AdminCompaniesState extends State<AdminCompanies> {
  final _search = TextEditingController();
  String _status = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _statusLabel => switch (_status) {
    'active' => 'Active',
    'inactive' => 'Inactive',
    _ => 'All',
  };

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(status: _status),
    );
    if (picked == null || !mounted) return;
    setState(() => _status = picked);
  }

  List<AdminCompany> get _visible {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final company in widget.companies)
        if (_status == 'all' ||
            (_status == 'active' && company.active) ||
            (_status == 'inactive' && !company.active))
          if (query.isEmpty ||
              company.name.toLowerCase().contains(query) ||
              company.code.toLowerCase().contains(query))
            company,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final companies = _visible;
    final query = _search.text.trim();
    return AdminCreateFab(
      label: 'Add company',
      onPressed: () => editCompany(context),
      child: ConnectsPage(
        extraBottom: 72,
        children: [
        ConnectsSearchField(
          hint: 'Search by name or code...',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        ConnectsFilterBar(
          label: _statusLabel,
          active: _status != 'all',
          onTap: _openFilters,
        ),
        if (companies.isEmpty)
          ConnectsCard(
            child: Text(
              query.isEmpty
                  ? 'No companies yet'
                  : 'No companies found matching your search',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final company in companies)
            _CompanyCard(
              company: company,
              actions: AdminWriteBar(
                onEdit: () => editCompany(context, company),
                onDelete: company.id == 1 || company.id == 2 || company.id == 3
                    ? null
                    : () => deleteCompany(context, company),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company, this.actions});

  final AdminCompany company;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      actions: actions,
      child: Row(
        children: [
          _Logo(url: company.logoUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (company.code.isNotEmpty)
                  Text(
                    company.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConnectsStatusChip(
            label: company.active ? 'Active' : 'Inactive',
            color: company.active ? colors.success : colors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: colors.raised,
        child: SizedBox(
          width: 40,
          height: 40,
          child: url.isEmpty
              ? Icon(Icons.apartment_outlined, size: 18, color: colors.textMuted)
              : Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => Icon(
                    Icons.apartment_outlined,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ),
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.status});

  final String status;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(context, _status),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All', 'all'),
            FilterOption('Active', 'active'),
            FilterOption('Inactive', 'inactive'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
      ],
    );
  }
}
