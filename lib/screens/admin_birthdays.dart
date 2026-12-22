import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_record_forms.dart';

/// Live birthday calendar, laid out like the website's management screen.
class AdminBirthdays extends StatefulWidget {
  const AdminBirthdays({super.key, required this.items});

  final List<AdminBirthday> items;

  @override
  State<AdminBirthdays> createState() => _AdminBirthdaysState();
}

class _AdminBirthdaysState extends State<AdminBirthdays> {
  final _search = TextEditingController();
  String _role = 'All Roles';
  String _company = 'All Companies';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters(List<String> roles, List<String> companies) async {
    final picked = await showModalBottomSheet<({String role, String company})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) {
        return _FilterSheet(
          role: _role,
          company: _company,
          roles: roles,
          companies: companies,
        );
      },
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
    final items = widget.items;
    final query = _search.text.trim().toLowerCase();
    final filtered = items.where((item) {
      final role = _role == 'All Roles' || item.role == _role;
      final company = _company == 'All Companies' || item.company == _company;
      final text = query.isEmpty || item.searchText.contains(query);
      return role && company && text;
    }).toList();
    final filteredOut =
        query.isNotEmpty || _role != 'All Roles' || _company != 'All Companies';
    final roles = _unique(items.map((item) => item.role));
    final companies = _unique(items.map((item) => item.company));
    final today = items.where((item) => item.today).length;
    final week = items.where((item) => item.daysUntil <= 7).length;
    final month = items.where((item) => item.daysUntil <= 30).length;
    return AdminCreateFab(
      label: 'Add birthday',
      onPressed: () => editBirthday(context),
      child: ConnectsPage(
        extraBottom: 72,
        children: [
        ConnectsGrid(
          gap: 10,
          children: [
            _Count(
              label: "Today's Birthdays",
              value: today,
              icon: Icons.card_giftcard_outlined,
              color: colors.success,
            ),
            _Count(
              label: 'This Week',
              value: week,
              icon: Icons.calendar_today_outlined,
              color: colors.caution,
            ),
            _Count(
              label: 'This Month',
              value: month,
              icon: Icons.calendar_month_outlined,
              color: colors.primary,
            ),
            _Count(
              label: 'Total Birthdays',
              value: items.length,
              icon: Icons.people_outline,
              color: colors.accent,
            ),
          ],
        ),
        ConnectsSearchField(
          hint: 'Search employees...',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        Text(
          '${filtered.length} of ${items.length} birthdays',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        ConnectsFilterBar(
          label: '$_role · $_company',
          active: _role != 'All Roles' || _company != 'All Companies',
          onTap: () => _openFilters(roles, companies),
        ),
        if (filtered.isEmpty)
          ConnectsCard(
            child: Text(
              filteredOut
                  ? 'No birthdays found matching your filters'
                  : 'No birthdays added yet',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final item in filtered)
            _BirthdayCard(
              item: item,
              actions: AdminWriteBar(
                onEdit: () => editBirthday(context, item),
                onDelete: item.id == null
                    ? null
                    : () => deleteBirthday(context, item),
              ),
            ),
        ],
      ),
    );
  }
}

List<String> _unique(Iterable<String> values) {
  final seen = <String>{};
  final names = <String>[];
  for (final value in values) {
    final name = value.trim();
    if (name.isEmpty || !seen.add(name.toLowerCase())) continue;
    names.add(name);
  }
  names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return names;
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      child: Row(
        children: [
          ConnectsSoftIcon(icon: icon, color: color, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: colors.textSecondary),
                ),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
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

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.role,
    required this.company,
    required this.roles,
    required this.companies,
  });

  final String role;
  final String company;
  final List<String> roles;
  final List<String> companies;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _role = widget.role;
  late String _company = widget.company;

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(context, (role: _role, company: _company)),
      children: [
        ConnectsChoiceGroup(
          label: 'Role',
          selected: _role,
          options: [
            const FilterOption('All Roles'),
            for (final role in widget.roles) FilterOption(role),
          ],
          onChanged: (value) => setState(() => _role = value),
        ),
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
    );
  }
}

class _BirthdayCard extends StatelessWidget {
  const _BirthdayCard({required this.item, this.actions});

  final AdminBirthday item;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final who = [
      item.role,
      item.company,
    ].where((part) => part.isNotEmpty).join(' • ');
    final age = item.showAge && item.age != null
        ? '${item.age} years'
        : 'Hidden';
    final days = item.today ? 'Today!' : '${item.daysUntil} days';
    return ConnectsCard(
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          if (who.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              who,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Fact(
                  label: 'Birth Date',
                  value: _written(item.birthDate),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Fact(label: 'Age', value: age),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Fact(
                  label: 'Next Birthday',
                  value: _written(item.nextBirthday),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Days Until',
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    ConnectsStatusChip(
                      label: days,
                      color: _daysColor(item, colors),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ConnectsStatusChip(
            label: item.announce ? 'Announce: Yes' : 'Announce: No',
            color: item.announce ? colors.success : colors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: colors.textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

Color _daysColor(AdminBirthday item, ConnectsColors colors) {
  if (item.today || item.daysUntil == 0) return colors.success;
  if (item.daysUntil <= 7) return colors.caution;
  if (item.daysUntil <= 30) return colors.primary;
  return colors.textMuted;
}

String _written(DateTime? value) {
  if (value == null) return '—';
  final day = value.day.toString().padLeft(2, '0');
  return '${monthShort[value.month - 1]} $day, ${value.year}';
}
