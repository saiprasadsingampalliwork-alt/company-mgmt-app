import 'package:flutter/material.dart';

import '../models/admin_nav.dart';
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
                  ConnectsDrawerRow(
                    icon: AdminNav.home.icon,
                    label: AdminNav.home.label,
                    selected: widget.selectedId == AdminNav.home.id,
                    onTap: () => widget.onSelect(AdminNav.home.id),
                  ),
                  for (final group in AdminNav.groups) ...[
                    ConnectsDrawerGroup(
                      label: group.label,
                      open: _open == group.id,
                      onTap: () => _toggle(group.id),
                    ),
                    if (_open == group.id)
                      for (final item in group.items)
                        ConnectsDrawerRow(
                          icon: item.icon,
                          label: item.label,
                          selected: widget.selectedId == item.id,
                          onTap: () => widget.onSelect(item.id),
                        ),
                  ],
                ],
              ),
            ),
            ConnectsDrawerFooter(onSignOut: widget.onSignOut),
          ],
        ),
      ),
    );
  }
}
