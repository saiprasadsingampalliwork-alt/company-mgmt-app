import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_editor.dart';
import 'admin_record_forms.dart';

/// People list. One company, or every company when [allCompanies] is set.
class AdminEmployees extends StatefulWidget {
  const AdminEmployees({
    super.key,
    required this.people,
    this.allCompanies = false,
    this.companyId,
  });

  final List<AdminPerson> people;

  /// System Management lists ASE Technologies, Eswari Group, and Eswari Capital together.
  final bool allCompanies;

  /// Set on a company screen so a new user is created in that company.
  final int? companyId;

  @override
  State<AdminEmployees> createState() => _AdminEmployeesState();
}

class _AdminEmployeesState extends State<AdminEmployees> {
  final _search = TextEditingController();
  String _role = 'All Roles';
  String _company = 'All Companies';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<String> get _companies {
    final ids = <String, int>{};
    for (final person in widget.people) {
      if (person.company.isEmpty) continue;
      final id = person.companyId ?? 99;
      final current = ids[person.company];
      if (current == null || id < current) ids[person.company] = id;
    }
    final names = ids.keys.toList()..sort((a, b) => ids[a]!.compareTo(ids[b]!));
    return names;
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<_EmployeeFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        role: _role,
        company: _company,
        companies: widget.allCompanies ? _companies : const [],
        includeAdmin: adminCanWrite(context),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _role = picked.role;
      _company = picked.company;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final query = _search.text.trim().toLowerCase();
    final people = widget.people.where((person) {
      final text =
          query.isEmpty ||
          person.name.toLowerCase().contains(query) ||
          person.username.toLowerCase().contains(query) ||
          person.email.toLowerCase().contains(query) ||
          person.phone.toLowerCase().contains(query);
      final role =
          _role == 'All Roles' ||
          person.role.toLowerCase() == _role.toLowerCase();
      final company = _company == 'All Companies' || person.company == _company;
      return text && role && company;
    }).toList();
    final filtering = _role != 'All Roles' || _company != 'All Companies';
    return AdminCreateFab(
      label: 'Add user',
      onPressed: () => createUser(context, companyId: widget.companyId),
      child: ConnectsPage(
      extraBottom: 72,
      children: [
        ConnectsSearchField(
          hint: 'Search users...',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        ConnectsFilterBar(
          label: widget.allCompanies
              ? (_company == 'All Companies' ? _role : '$_role · $_company')
              : _role,
          active: filtering,
          onTap: _openFilters,
        ),
        if (widget.allCompanies)
          Text(
            'All (${people.length})',
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        if (people.isEmpty)
          ConnectsCard(
            child: Text(
              'No users found',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final person in people)
            _PersonCard(
              person: person,
              onTap: () => _openPerson(context, person),
              actions: AdminWriteBar(
                onEdit: person.recordId == null
                    ? null
                    : () => editUser(context, person),
                toggleLabel: person.active ? 'Deactivate' : 'Activate',
                onToggle: person.recordId == null
                    ? null
                    : () => toggleUser(context, person),
                onDelete: person.recordId == null
                    ? null
                    : () => deleteUser(context, person),
              ),
            ),
      ],
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.person,
    required this.onTap,
    this.actions,
  });

  final AdminPerson person;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final contact = person.email.isNotEmpty ? person.email : person.username;
    return ConnectsCard(
      onTap: onTap,
      actions: actions,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(letter: _initial(person.name), size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name.isEmpty ? 'Unnamed' : person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (contact.isNotEmpty)
                  Text(
                    contact,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (person.role.isNotEmpty) _OutlineTag(label: person.role),
                    if (person.marketingCategory.isNotEmpty)
                      _OutlineTag(
                        label: person.marketingCategory.toUpperCase(),
                        color: const Color(0xFF7C3AED),
                      ),
                    if (person.company.isNotEmpty)
                      Text(
                        person.company,
                        style: TextStyle(fontSize: 11, color: colors.textMuted),
                      ),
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

class _Avatar extends StatelessWidget {
  const _Avatar({required this.letter, required this.size});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _OutlineTag extends StatelessWidget {
  const _OutlineTag({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: ink.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: ink),
      ),
    );
  }
}

void _openPerson(BuildContext context, AdminPerson person) {
  showModalBottomSheet<void>(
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
          return _PersonDetail(
            person: person,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _PersonDetail extends StatelessWidget {
  const _PersonDetail({required this.person, required this.scrollController});

  final AdminPerson person;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final employee = person.role.toLowerCase() == 'employee';
    final manager = !employee
        ? 'Not applicable'
        : person.managerName.isEmpty
        ? 'Not assigned'
        : person.managerName;
    final roleColor = _roleColor(colors, person.role);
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
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Close',
              visualDensity: VisualDensity.compact,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 20),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.raised,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _Avatar(letter: _initials(person.name), size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          person.name.isEmpty ? 'Unnamed' : person.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (person.username.isNotEmpty)
                          Text(
                            '@${person.username}',
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.textMuted,
                            ),
                          ),
                        if (person.role.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _OutlineTag(label: person.role, color: roleColor),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _ContactLine(
            icon: Icons.mail_outline,
            label: 'Email',
            value: _or(person.email, 'Not provided'),
          ),
          _ContactLine(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: _or(person.phone, 'Not provided'),
          ),
          const _Heading('Address'),
          if (person.presentAddress.isEmpty && person.permanentAddress.isEmpty)
            const _AddressBlock(label: 'Address', value: 'Not provided')
          else ...[
            if (person.presentAddress.isNotEmpty)
              _AddressBlock(
                label: 'Present Address',
                value: person.presentAddress,
              ),
            if (person.permanentAddress.isNotEmpty)
              _AddressBlock(
                label: 'Permanent Address',
                value: person.permanentAddress,
              ),
          ],
          const _Heading('Work'),
          _FactList(
            rows: [
              ('Designation', _or(person.designation, 'Not specified')),
              (
                'Joining Date',
                person.joiningDate == null
                    ? 'Not specified'
                    : _written(person.joiningDate!),
              ),
              ('Company', _or(person.company, 'Not assigned')),
              ('Manager', manager),
              ('Status', _statusLabel(person.status)),
              (
                'Created',
                person.createdAt == null
                    ? 'Not specified'
                    : _written(person.createdAt!),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _UserId(person.username.isEmpty ? 'Not provided' : person.username),
          if (person.bloodGroup.isNotEmpty || person.aadhar.isNotEmpty) ...[
            const _Heading('Personal Details'),
            _FactList(
              rows: [
                if (person.bloodGroup.isNotEmpty)
                  ('Blood Group', person.bloodGroup),
                if (person.aadhar.isNotEmpty) ('Aadhar Number', person.aadhar),
              ],
            ),
          ],
          if (person.bankName.isNotEmpty ||
              person.bankAccount.isNotEmpty ||
              person.bankIfsc.isNotEmpty) ...[
            const _Heading('Bank Details'),
            _FactList(
              rows: [
                if (person.bankName.isNotEmpty) ('Bank Name', person.bankName),
                if (person.bankAccount.isNotEmpty)
                  ('Account Number', person.bankAccount),
                if (person.bankIfsc.isNotEmpty) ('IFSC Code', person.bankIfsc),
              ],
            ),
          ],
          if (person.emergencyName.isNotEmpty ||
              person.emergencyName2.isNotEmpty) ...[
            const _Heading('Emergency Contacts'),
            if (person.emergencyName.isNotEmpty)
              _Contact(
                label: 'Contact 1',
                name: person.emergencyName,
                relation: person.emergencyRelation,
                phone: person.emergencyPhone,
              ),
            if (person.emergencyName2.isNotEmpty)
              _Contact(
                label: 'Contact 2',
                name: person.emergencyName2,
                relation: person.emergencyRelation2,
                phone: person.emergencyPhone2,
              ),
          ],
        ],
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressBlock extends StatelessWidget {
  const _AddressBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                softWrap: true,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FactList extends StatelessWidget {
  const _FactList({required this.rows});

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
                    width: 108,
                    child: Text(
                      rows[index].$1,
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rows[index].$2,
                      softWrap: true,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.35,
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

class _UserId extends StatelessWidget {
  const _UserId(this.value);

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
              'User ID',
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              softWrap: true,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _roleColor(ConnectsColors colors, String role) {
  switch (role.toLowerCase()) {
    case 'admin':
      return colors.accent;
    case 'hr':
      return colors.primary;
    case 'manager':
      return colors.primary;
    default:
      return colors.textSecondary;
  }
}

String _statusLabel(String status) {
  if (status == 'pending') return 'Pending Approval';
  if (status.isEmpty) return 'Not specified';
  return '${status[0].toUpperCase()}${status.substring(1)}';
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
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

class _Contact extends StatelessWidget {
  const _Contact({
    required this.label,
    required this.name,
    required this.relation,
    required this.phone,
  });

  final String label;
  final String name;
  final String relation;
  final String phone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final who = relation.isEmpty ? name : '$name — $relation';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
              Text(
                who,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (phone.isNotEmpty)
                Text(
                  phone,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployeeFilters {
  const _EmployeeFilters({required this.role, required this.company});

  final String role;
  final String company;
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.role,
    required this.company,
    required this.companies,
    required this.includeAdmin,
  });

  final String role;
  final String company;
  final List<String> companies;

  /// Managers share this screen and do not filter by the admin role.
  final bool includeAdmin;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _role = widget.role;
  late String _company = widget.company;

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(
        context,
        _EmployeeFilters(role: _role, company: _company),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Role',
          selected: _role,
          options: [
            const FilterOption('All Roles'),
            if (widget.includeAdmin) const FilterOption('Admin'),
            const FilterOption('HR'),
            const FilterOption('Manager'),
            const FilterOption('Employee'),
          ],
          onChanged: (value) => setState(() => _role = value),
        ),
        if (widget.companies.isNotEmpty) ...[
          const SizedBox(height: 16),
          ConnectsChoiceGroup(
            label: 'Company',
            selected: _company,
            options: [
              const FilterOption('All Companies'),
              for (final company in widget.companies) FilterOption(company),
            ],
            onChanged: (value) => setState(() => _company = value),
          ),
        ],
      ],
    );
  }
}

String _initial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed[0].toUpperCase();
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  final letters = parts.take(2).map((part) => part[0].toUpperCase()).join();
  return letters;
}

String _or(String value, String fallback) => value.isEmpty ? fallback : value;

String _written(DateTime value) {
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  return '${monthShort[local.month - 1]} $day, ${local.year}';
}
