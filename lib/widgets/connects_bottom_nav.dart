import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/connects_colors.dart';
import 'connects_icon.dart';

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
    return ConnectsNavBar(
      tabs: [
        for (final item in items)
          ConnectsNavTab(
            label: item.label,
            icon: selected == item.section ? item.selectedIcon : item.icon,
            selected: selected == item.section,
            onTap: () => onSelect(item.section),
          ),
      ],
    );
  }
}

/// The bottom bar frame: white, a hairline on top, equal-width tabs.
class ConnectsNavBar extends StatelessWidget {
  const ConnectsNavBar({super.key, required this.tabs});

  final List<Widget> tabs;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [for (final tab in tabs) Expanded(child: tab)],
            ),
          ),
        ),
      ),
    );
  }
}

class ConnectsNavTab extends StatelessWidget {
  const ConnectsNavTab({
    super.key,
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: selected
                  ? colors.soften(colors.primary, 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(99),
            ),
            child: ConnectsIcon(icon, size: 24, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? colors.textPrimary : colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
