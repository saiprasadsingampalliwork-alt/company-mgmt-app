import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_colors.dart';
import 'connects_logo.dart';
import 'connects_switch.dart';
import 'connects_icon.dart';

/// Drawer width shared by every account type.
double connectsDrawerWidth(BuildContext context) =>
    math.min(300.0, MediaQuery.sizeOf(context).width * 0.86);

class ConnectsDrawerHeader extends StatelessWidget {
  const ConnectsDrawerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Row(
        children: [
          const ConnectsLogo(size: 26),
          const SizedBox(width: 10),
          Text(
            'CONNECTS',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// One destination in a drawer list.
class ConnectsDrawerRow extends StatelessWidget {
  const ConnectsDrawerRow({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.indent = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(left: indent, bottom: 1),
      child: Material(
        color: selected
            ? colors.soften(colors.primary, 0.09)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  ConnectsIcon(
                    icon,
                    size: 22,
                    color: selected ? colors.primary : colors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected ? colors.primary : colors.textPrimary,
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

/// A collapsible company heading in the admin drawer.
class ConnectsDrawerGroup extends StatelessWidget {
  const ConnectsDrawerGroup({
    super.key,
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 1),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: open ? colors.textPrimary : colors.textMuted,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? 0.25 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: ConnectsIcon(
                      Icons.chevron_right,
                      size: 18,
                      color: colors.textMuted,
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

/// The signed-in account and the sign-out button at the foot of a drawer.
class ConnectsDrawerFooter extends StatelessWidget {
  const ConnectsDrawerFooter({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 4, 4),
            child: Row(
              children: [
                ConnectsIcon(
                  model.darkMode ? Icons.dark_mode : Icons.dark_mode_outlined,
                  size: 19,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Dark Mode',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                ConnectsSwitch(
                  key: const Key('dark-mode'),
                  value: model.darkMode,
                  onChanged: model.setDarkMode,
                ),
              ],
            ),
          ),
          Row(
            children: [
              ConnectsAvatar(name: model.fullName, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      model.roleLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: onSignOut,
                icon: ConnectsIcon(
                  Icons.logout,
                  color: colors.textSecondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Initials on a soft tinted circle. The tint follows the name so a list stays varied.
class ConnectsAvatar extends StatelessWidget {
  const ConnectsAvatar({super.key, required this.name, this.size = 36});

  final String name;
  final double size;

  static const _tints = [
    Color(0xFF1E4FD8),
    Color(0xFF7C3AED),
    Color(0xFF0E9384),
    Color(0xFFDB5A0F),
    Color(0xFFC0267C),
    Color(0xFF3B7A12),
  ];

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? '?'
        : (words.first[0] + (words.length > 1 ? words.last[0] : ''))
              .toUpperCase();
    final tint =
        _tints[trimmed.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
            _tints.length];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(
            initials,
            style: TextStyle(
              fontSize: size * 0.36,
              fontWeight: FontWeight.w700,
              color: tint,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class ConnectsDrawer extends StatelessWidget {
  const ConnectsDrawer({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onSignOut,
  });

  final AppSection selected;
  final ValueChanged<AppSection> onSelect;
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
                  for (final section in AppSection.values)
                    ConnectsDrawerRow(
                      icon: section.icon,
                      label: section.menuLabel,
                      selected: section == selected,
                      onTap: () => onSelect(section),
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
