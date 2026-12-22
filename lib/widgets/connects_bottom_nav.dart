import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/connects_colors.dart';

/// Daily staff destinations. The drawer keeps the occasional screens.
class ConnectsBottomNav extends StatelessWidget {
  const ConnectsBottomNav({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final AppSection selected;
  final ValueChanged<AppSection> onSelect;

  static const items =
      <
        ({
          AppSection section,
          String label,
          IconData icon,
          IconData selectedIcon,
        })
      >[
        (
          section: AppSection.dashboard,
          label: 'Home',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
        ),
        (
          section: AppSection.calls,
          label: 'Calls',
          icon: Icons.phone_outlined,
          selectedIcon: Icons.phone,
        ),
        (
          section: AppSection.leads,
          label: 'Leads',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
        (
          section: AppSection.tasks,
          label: 'Tasks',
          icon: Icons.checklist_outlined,
          selectedIcon: Icons.checklist,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: colors.border.withValues(alpha: light ? 0.8 : 1),
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                for (final item in items)
                  Expanded(
                    child: _NavTab(
                      label: item.label,
                      icon: selected == item.section
                          ? item.selectedIcon
                          : item.icon,
                      selected: selected == item.section,
                      onTap: () => onSelect(item.section),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primary : colors.textMuted;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: selected
                    ? colors.soften(colors.primary, 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Icon(icon, size: 20, color: color),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
