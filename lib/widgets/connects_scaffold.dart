import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_colors.dart';
import 'connects_button.dart';
import 'connects_sheet.dart';
import 'connects_icon.dart';

class ConnectsScaffold extends StatefulWidget {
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
  State<ConnectsScaffold> createState() => _ConnectsScaffoldState();
}

class _ConnectsScaffoldState extends State<ConnectsScaffold> {
  final _slot = _BarSlot();
  var _drawerOpen = false;
  var _notificationsOpen = false;

  @override
  void dispose() {
    _slot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final widget = this.widget;
    return Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: colors.background,
      drawer: widget.drawer,
      onDrawerChanged: (open) => setState(() => _drawerOpen = open),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading:
            widget.leading ??
            (widget.onMenu == null
                ? null
                : IconButton(
                    tooltip: 'Open menu',
                    onPressed: widget.onMenu,
                    icon: ConnectsIcon(
                      Icons.menu,
                      size: 24,
                      active: _drawerOpen,
                    ),
                  )),
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        actions: [
          ListenableBuilder(
            listenable: _slot,
            builder: (context, _) {
              final action = _slot.current;
              if (action == null) return const SizedBox.shrink();
              return IconButton(
                tooltip: action.tooltip,
                onPressed: action.onPressed,
                icon: ConnectsIcon(action.icon, size: 24),
              );
            },
          ),
          if (widget.showBell)
            IconButton(
              tooltip: 'Notifications',
              onPressed: () async {
                setState(() => _notificationsOpen = true);
                await showNotifications(context);
                if (mounted) setState(() => _notificationsOpen = false);
              },
              icon: Badge(
                isLabelVisible: model.unreadNotifications > 0,
                smallSize: 8,
                backgroundColor: colors.danger,
                child: ConnectsIcon(
                  Icons.notifications_outlined,
                  size: 24,
                  active: _notificationsOpen,
                ),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: _BarScope(slot: _slot, child: widget.body),
    );
  }
}

class _BarScope extends InheritedWidget {
  const _BarScope({required this.slot, required super.child});

  final _BarSlot slot;

  @override
  bool updateShouldNotify(_BarScope oldWidget) => slot != oldWidget.slot;
}

class _BarSlot extends ChangeNotifier {
  final _entries = <_ConnectsBarActionState>[];
  bool _scheduled = false;

  ConnectsBarAction? get current =>
      _entries.isEmpty ? null : _entries.last.widget;

  void add(_ConnectsBarActionState entry) {
    _entries.add(entry);
    _refresh();
  }

  void remove(_ConnectsBarActionState entry) {
    _entries.remove(entry);
    _refresh();
  }

  /// Listeners rebuild the app bar, which is not allowed mid-build or mid-dispose.
  void _refresh() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (hasListeners) notifyListeners();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}

/// Puts one icon action in the enclosing [ConnectsScaffold] app bar, beside
/// the bell, for as long as [child] is on screen.
class ConnectsBarAction extends StatefulWidget {
  const ConnectsBarAction({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    required this.child,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Widget child;

  /// Whether a [ConnectsScaffold] above [context] can show a bar action.
  static bool available(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BarScope>() != null;

  @override
  State<ConnectsBarAction> createState() => _ConnectsBarActionState();
}

class _ConnectsBarActionState extends State<ConnectsBarAction> {
  _BarSlot? _slot;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final slot = context.dependOnInheritedWidgetOfExactType<_BarScope>()?.slot;
    if (slot == _slot) return;
    _slot?.remove(this);
    _slot = slot?..add(this);
  }

  @override
  void didUpdateWidget(ConnectsBarAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tooltip != widget.tooltip || oldWidget.icon != widget.icon) {
      _slot?._refresh();
    }
  }

  @override
  void dispose() {
    _slot?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
                    leading: ConnectsIcon(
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
            leading: ConnectsIcon(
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
