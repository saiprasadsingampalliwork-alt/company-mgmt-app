import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/admin_nav.dart';
import '../state/app_model.dart';
import '../theme/connects_colors.dart';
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
    final model = AppScope.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final drawerWidth = math.min(300.0, screenWidth * 0.86);
    return Drawer(
      width: drawerWidth,
      backgroundColor: colors.drawer,
      child: SafeArea(
        child: Column(
          children: [
            const ConnectsDrawerHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                children: [
                  for (final item in items)
                    _Row(
                      icon: item.icon,
                      label: item.label,
                      selected: item.id == selectedId,
                      onTap: () => onSelect(item.id),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 4),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0x1FFFFFFF))),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0x29FFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            Icons.person_outline,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              model.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              model.roleLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xB3FFFFFF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Spacer(),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: onSignOut,
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
                    child: InkWell(
                      onTap: () => onSelect(item.id),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: item.id == selectedId
                                ? colors.primary
                                : colors.textMuted,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: item.id == selectedId
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: item.id == selectedId
                                  ? colors.primary
                                  : colors.textMuted,
                            ),
                          ),
                        ],
                      ),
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

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : const Color(0xFFE9E4F5);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? const Color(0xFF3A315C) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
