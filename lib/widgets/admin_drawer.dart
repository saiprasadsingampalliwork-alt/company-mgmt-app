import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/admin_nav.dart';
import '../state/app_model.dart';
import '../theme/connects_colors.dart';
import 'connects_drawer.dart';

/// Company-grouped sidebar for the admin account.
class AdminDrawer extends StatefulWidget {
  const AdminDrawer({
    super.key,
    required this.selectedId,
    required this.onSelect,
    required this.onSignOut,
  });

  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onSignOut;

  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer> {
  String? _open;

  @override
  void initState() {
    super.initState();
    _open = AdminNav.groupIdOf(widget.selectedId);
  }

  @override
  void didUpdateWidget(AdminDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId == widget.selectedId) return;
    final group = AdminNav.groupIdOf(widget.selectedId);
    if (group != null) _open = group;
  }

  void _toggle(String groupId) {
    setState(() => _open = _open == groupId ? null : groupId);
  }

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
                  _NavRow(
                    icon: AdminNav.home.icon,
                    label: AdminNav.home.label,
                    selected: widget.selectedId == AdminNav.home.id,
                    onTap: () => widget.onSelect(AdminNav.home.id),
                  ),
                  const _Rule(),
                  for (final group in AdminNav.groups) ...[
                    _GroupHeader(
                      label: group.label,
                      open: _open == group.id,
                      onTap: () => _toggle(group.id),
                    ),
                    if (_open == group.id)
                      for (final item in group.items)
                        _NavRow(
                          icon: item.icon,
                          label: item.label,
                          selected: widget.selectedId == item.id,
                          indent: 14,
                          onTap: () => widget.onSelect(item.id),
                        ),
                    const _Rule(),
                  ],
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
                        onPressed: widget.onSignOut,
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

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    open ? Icons.expand_more : Icons.chevron_right,
                    size: 18,
                    color: const Color(0xFFC4B8DC),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: Color(0xFFC4B8DC),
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

class _NavRow extends StatelessWidget {
  const _NavRow({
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
    final color = selected ? Colors.white : const Color(0xFFE9E4F5);
    return Padding(
      padding: EdgeInsets.only(left: indent, bottom: 2),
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

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Divider(height: 1, color: Color(0x1FFFFFFF)),
    );
  }
}
