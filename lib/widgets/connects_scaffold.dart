import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_colors.dart';
import 'connects_button.dart';
import 'connects_sheet.dart';

class ConnectsScaffold extends StatelessWidget {
  const ConnectsScaffold({
    super.key,
    required this.title,
    required this.body,
    this.scaffoldKey,
    this.drawer,
    this.onMenu,
    this.leading,
    this.showBell = true,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  final String title;
  final Widget body;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final Widget? drawer;
  final VoidCallback? onMenu;
  final Widget? leading;
  final bool showBell;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: colors.background,
      drawer: drawer,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading:
            leading ??
            (onMenu == null
                ? null
                : IconButton(
                    tooltip: 'Open menu',
                    onPressed: onMenu,
                    icon: const Icon(Icons.menu, size: 22),
                  )),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (showBell)
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => showNotifications(context),
              icon: Badge(
                isLabelVisible: model.unreadNotifications > 0,
                smallSize: 8,
                backgroundColor: colors.danger,
                child: const Icon(Icons.notifications_outlined, size: 22),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: bottomNavigationBar,
      body: body,
    );
  }
}

Future<void> showNotifications(BuildContext context) async {
  final model = AppScope.of(context);
  model.markNotificationsRead();
  await showConnectsSheet<void>(context, _NotificationsSheet(model: model));
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet({required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsSheetFrame(
      title: 'Notifications',
      footer: ConnectsButton(
        label: 'Close',
        primary: false,
        onPressed: () => Navigator.pop(context),
      ),
      child: model.staffSnapshot != null
          ? _LiveNotifications(
              items: model.staffSnapshot!.notifications.isNotEmpty
                  ? model.staffSnapshot!.notifications
                  : model.staffSnapshot!.announcements,
            )
          : model.adminSnapshot != null
          ? _LiveNotifications(items: model.adminSnapshot!.notifications)
          : Column(
              children: [
                for (final item in model.announcements) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.campaign_outlined,
                      color: item.priority == 'High'
                          ? colors.danger
                          : colors.caution,
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'By ${item.author}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: colors.border),
                ],
              ],
            ),
    );
  }
}

class _LiveNotifications extends StatelessWidget {
  const _LiveNotifications({required this.items});

  final List<AdminCard> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (items.isEmpty) {
      return Text(
        'No notifications.',
        style: TextStyle(fontSize: 13, color: colors.textSecondary),
      );
    }
    return Column(
      children: [
        for (final item in items.take(30)) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              item.status == 'Unread'
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none,
              color: item.status == 'Unread'
                  ? colors.primary
                  : colors.textMuted,
            ),
            title: Text(
              item.title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              item.detail.isEmpty ? item.subtitle : item.detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ),
          Divider(height: 1, color: colors.border),
        ],
      ],
    );
  }
}
