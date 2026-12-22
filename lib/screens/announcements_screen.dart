import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final _search = TextEditingController();
  String _priority = 'All Priorities';
  String _status = 'Active';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final items = AppScope.of(context).announcements.where((item) {
      final priorityOk =
          _priority == 'All Priorities' || item.priority == _priority;
      final statusOk =
          _status == 'All' ||
          (_status == 'Active' && item.active) ||
          (_status == 'Expired' && !item.active);
      return priorityOk &&
          statusOk &&
          matchesQuery(_search.text, [item.title, item.body, item.author]);
    }).toList();
    final total = AppScope.of(context).announcements.length;

    return ConnectsPage(
      children: [
        ConnectsSearchField(
          hint: 'Search announcements',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        Text(
          '${items.length} of $total announcements',
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        ConnectsSelectField(
          value: _priority,
          options: const ['All Priorities', 'High', 'Medium', 'Low'],
          onChanged: (value) => setState(() => _priority = value),
        ),
        ConnectsSelectField(
          value: _status,
          options: const ['Active', 'Expired', 'All'],
          onChanged: (value) => setState(() => _status = value),
        ),
        if (items.isEmpty)
          const _Empty(message: 'No announcements match these filters.')
        else
          for (final item in items)
            _AnnouncementCard(
              item: item,
              onTap: () =>
                  showConnectsSheet(context, _AnnouncementDetail(item: item)),
            ),
      ],
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item, required this.onTap});

  final Announcement item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ConnectsStatusChip(
                label: item.priority,
                color: _priorityColor(item.priority, colors),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'By ${item.author} · ${item.body}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ConnectsStatusChip(
                label: item.active ? 'Active' : 'Expired',
                color: item.active ? colors.success : colors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.expiry,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnnouncementDetail extends StatelessWidget {
  const _AnnouncementDetail({required this.item});

  final Announcement item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsSheetFrame(
      title: 'Announcement',
      footer: ConnectsButton(
        label: 'Close',
        primary: false,
        onPressed: () => Navigator.pop(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ConnectsStatusChip(
                label: item.priority,
                color: _priorityColor(item.priority, colors),
              ),
              ConnectsStatusChip(
                label: item.active ? 'Active' : 'Expired',
                color: item.active ? colors.success : colors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'By ${item.author}',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            item.expiry,
            style: TextStyle(fontSize: 12, color: colors.textMuted),
          ),
          const SizedBox(height: 12),
          Text(
            item.body,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ConnectsCard(
      child: Text(
        message,
        style: TextStyle(fontSize: 12, color: context.colors.textSecondary),
      ),
    );
  }
}

Color _priorityColor(String priority, ConnectsColors colors) {
  switch (priority) {
    case 'High':
      return colors.danger;
    case 'Medium':
      return colors.caution;
    case 'Low':
      return colors.success;
    default:
      return colors.primaryText;
  }
}
