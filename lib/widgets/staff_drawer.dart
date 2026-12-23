import 'package:flutter/material.dart';

import '../models/admin_nav.dart';
import '../theme/connects_colors.dart';
import 'connects_bottom_nav.dart';
import 'connects_drawer.dart';

/// Company screens for the signed-in staff or manager account.
class StaffDrawer extends StatelessWidget {
  const StaffDrawer({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
    required this.onSignOut,
  });

  final List<AdminDestination> items;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Drawer(
      width: connectsDrawerWidth(context),
      backgroundColor: colors.drawer,
      child: SafeArea(
        child: Column(
          children: [
            const ConnectsDrawerHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                children: [
                  for (final item in items)
                    ConnectsDrawerRow(
                      icon: item.icon,
                      label: item.label,
                      selected: item.id == selectedId,
                      onTap: () => onSelect(item.id),
                    ),
                ],
              ),
            ),
            ConnectsDrawerFooter(onSignOut: onSignOut),
          ],
        ),
      ),
    );
  }
}

class StaffBottomNav extends StatelessWidget {
  const StaffBottomNav({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
  });

  final List<AdminDestination> items;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return ConnectsNavBar(
      tabs: [
        for (final item in items)
          ConnectsNavTab(
            label: item.label,
            icon: item.icon,
            selected: item.id == selectedId,
            onTap: () => onSelect(item.id),
          ),
      ],
    );
  }
}
