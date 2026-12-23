import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _search = TextEditingController();
  final _entries = MockData.activity();
  String _category = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visible = _entries.where((entry) {
      final categoryOk = _category == 'All' || entry.category == _category;
      return categoryOk &&
          matchesQuery(_search.text, [
            entry.actor,
            entry.action,
            entry.target,
            entry.category,
          ]);
    }).toList();

    final groups = <DateTime, List<ActivityEntry>>{};
    for (final entry in visible) {
      final day = dateOnly(entry.at);
      groups.putIfAbsent(day, () => []).add(entry);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return ConnectsPage(
      children: [
        Text(
          'Calls, leads, projects, and sign-ins from the team',
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: ConnectsSearchField(
                hint: 'Search people or actions',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: ConnectsSelectField(
                value: _category,
                options: const ['All', ...kActivityCategories],
                onChanged: (value) => setState(() => _category = value),
              ),
            ),
          ],
        ),
        if (visible.isEmpty)
          ConnectsCard(
            child: Text(
              'No activity matches this search.',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final day in days) ...[
            Text(
              formatFullDate(day),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            for (final entry in groups[day]!) _ActivityRow(entry: entry),
          ],
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.entry});

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = switch (entry.category) {
      'Call' => colors.primary,
      'Lead' => colors.success,
      'Project' => colors.accent,
      _ => colors.textSecondary,
    };
    final icon = switch (entry.category) {
      'Call' => Icons.phone_outlined,
      'Lead' => Icons.person_outline,
      'Project' => Icons.apartment_outlined,
      _ => Icons.login,
    };
    final time = TimeOfDay.fromDateTime(entry.at).format(context);
    return ConnectsCard(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      shadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soften(tone, 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SizedBox(
              width: 28,
              height: 28,
              child: ConnectsIcon(icon, size: 15, color: tone),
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
                      fontSize: 13,
                      height: 1.3,
                      color: colors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: entry.actor,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: ' ${entry.action}'),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (entry.target.trim().isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    entry.target,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(time, style: TextStyle(fontSize: 11, color: colors.textMuted)),
        ],
      ),
    );
  }
}
