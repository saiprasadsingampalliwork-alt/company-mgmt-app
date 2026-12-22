import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_announcement_form.dart';
import 'admin_record_forms.dart';

/// Live announcement list, laid out like the website's management screen.
class AdminAnnouncements extends StatefulWidget {
  const AdminAnnouncements({super.key, required this.items});

  final List<AdminCard> items;

  @override
  State<AdminAnnouncements> createState() => _AdminAnnouncementsState();
}

class _AdminAnnouncementsState extends State<AdminAnnouncements> {
  final _search = TextEditingController();
  String _priority = 'All Priorities';
  String _role = 'All Roles';
  String _status = 'All Status';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final picked =
        await showModalBottomSheet<
          ({String priority, String role, String status})
        >(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withValues(alpha: 0.45),
          builder: (context) {
            return _FilterSheet(
              priority: _priority,
              role: _role,
              status: _status,
            );
          },
        );
    if (picked == null || !mounted) return;
    setState(() {
      _priority = picked.priority;
      _role = picked.role;
      _status = picked.status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final query = _search.text.trim().toLowerCase();
    final filtered = widget.items.where((item) {
      final priority =
          _priority == 'All Priorities' ||
          item.status.toLowerCase() == _priority.toLowerCase();
      final role =
          _role == 'All Roles' ||
          item.roles.any((value) => value.toLowerCase() == _role.toLowerCase());
      final status =
          _status == 'All Status' ||
          (_status == 'Active' && item.active) ||
          (_status == 'Inactive' && !item.active);
      final text =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.detail.toLowerCase().contains(query) ||
          item.author.toLowerCase().contains(query);
      return priority && role && status && text;
    }).toList();
    final filteredOut =
        query.isNotEmpty ||
        _priority != 'All Priorities' ||
        _role != 'All Roles' ||
        _status != 'All Status';
    return AdminCreateFab(
      label: 'Create announcement',
      onPressed: () => showAnnouncementForm(context),
      child: ConnectsPage(
        extraBottom: 72,
        children: [
        ConnectsSearchField(
          hint: 'Search announcement',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        ConnectsFilterBar(
          label: '$_priority · $_role · $_status',
          active:
              _priority != 'All Priorities' ||
              _role != 'All Roles' ||
              _status != 'All Status',
          onTap: _openFilters,
        ),
        if (filtered.isEmpty)
          ConnectsCard(
            child: Text(
              filteredOut
                  ? 'No announcements found matching your filters'
                  : 'No announcements found',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final item in filtered)
            _AnnouncementCard(
              item: item,
              onTap: () => _openAnnouncement(context, item),
            ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.priority,
    required this.role,
    required this.status,
  });

  final String priority;
  final String role;
  final String status;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _priority = widget.priority;
  late String _role = widget.role;
  late String _status = widget.status;

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(context, (
        priority: _priority,
        role: _role,
        status: _status,
      )),
      children: [
        ConnectsChoiceGroup(
          label: 'Priority',
          selected: _priority,
          options: const [
            FilterOption('All Priorities'),
            FilterOption('High'),
            FilterOption('Medium'),
            FilterOption('Low'),
          ],
          onChanged: (value) => setState(() => _priority = value),
        ),
        ConnectsChoiceGroup(
          label: 'Role',
          selected: _role,
          options: const [
            FilterOption('All Roles'),
            FilterOption('Admin'),
            FilterOption('HR'),
            FilterOption('Manager'),
            FilterOption('Employee'),
          ],
          onChanged: (value) => setState(() => _role = value),
        ),
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All Status'),
            FilterOption('Active'),
            FilterOption('Inactive'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
      ],
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item, required this.onTap});

  final AdminCard item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final priority = _priorityColor(item.status, colors);
    return ConnectsCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(Icons.campaign_outlined, size: 16, color: priority),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (item.status.isNotEmpty) ...[
                const SizedBox(width: 8),
                ConnectsStatusChip(label: item.status, color: priority),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'By ${item.author.isEmpty ? 'Unknown' : item.author}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          if (item.detail.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              ConnectsStatusChip(
                label: item.active ? 'Active' : 'Inactive',
                color: item.active ? colors.success : colors.textMuted,
              ),
              if (item.documentName.isNotEmpty) ...[
                const SizedBox(width: 6),
                ConnectsStatusChip(label: 'Doc', color: colors.primary),
              ],
              const Spacer(),
              Text(
                item.expiresAt == null
                    ? 'No expiry'
                    : _written(item.expiresAt!),
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens at 60% of the screen. Scrolling the message grows it to 90%.
void _openAnnouncement(BuildContext context, AdminCard item) {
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
          return _AnnouncementDetail(
            item: item,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _AnnouncementDetail extends StatelessWidget {
  const _AnnouncementDetail({
    required this.item,
    required this.scrollController,
  });

  final AdminCard item;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final priority = _priorityColor(item.status, colors);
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
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.campaign_outlined, size: 18, color: priority),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: priority,
                  ),
                ),
              ),
              if (item.status.isNotEmpty) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: ConnectsStatusChip(
                    label: item.status,
                    color: priority,
                  ),
                ),
              ],
              IconButton(
                tooltip: 'Close',
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Message',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.raised,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                item.detail.isEmpty ? 'No message.' : item.detail,
                style: const TextStyle(fontSize: 14, height: 1.45),
              ),
            ),
          ),
          if (item.companies.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Companies',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final company in item.companies)
                  _OutlineChip(label: company),
              ],
            ),
          ],
          if (item.roles.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Target Roles',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final role in item.roles) _OutlineChip(label: role),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Details',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _DetailLine(
            icon: Icons.person_outline,
            label: 'Created by',
            value: item.author.isEmpty ? 'Unknown' : item.author,
          ),
          if (item.createdAt != null)
            _DetailLine(
              icon: Icons.calendar_today_outlined,
              label: 'Created',
              value: _written(item.createdAt!),
            ),
          if (item.expiresAt != null)
            _DetailLine(
              icon: Icons.event_outlined,
              label: 'Expires',
              value: _written(item.expiresAt!),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: colors.textMuted),
                const SizedBox(width: 8),
                Text(
                  'Status',
                  style: TextStyle(fontSize: 13, color: colors.textMuted),
                ),
                const SizedBox(width: 8),
                ConnectsStatusChip(
                  label: item.active ? 'Active' : 'Inactive',
                  color: item.active ? colors.success : colors.textMuted,
                ),
              ],
            ),
          ),
          if (item.id != null) ...[
            const SizedBox(height: 16),
            ConnectsButton(
              label: 'Edit',
              icon: Icons.edit_outlined,
              onPressed: () {
                Navigator.pop(context);
                showAnnouncementForm(context, item: item);
              },
            ),
            const SizedBox(height: 8),
            ConnectsButton(
              label: 'Delete',
              icon: Icons.delete_outline,
              primary: false,
              foreground: colors.danger,
              onPressed: () => deleteAnnouncement(context, item),
            ),
          ],
        ],
      ),
    );
  }
}

class _OutlineChip extends StatelessWidget {
  const _OutlineChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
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
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colors.textMuted),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: TextStyle(fontSize: 13, color: colors.textMuted),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

Color _priorityColor(String priority, ConnectsColors colors) {
  switch (priority.toLowerCase()) {
    case 'high':
      return colors.danger;
    case 'medium':
      return colors.caution;
    case 'low':
      return colors.success;
    default:
      return colors.primary;
  }
}

String _written(DateTime value) {
  final date = value.toLocal();
  return '${monthShort[date.month - 1]} ${date.day}, ${date.year}';
}
