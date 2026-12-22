import 'package:flutter/material.dart';

import '../models/models.dart';
import '../models/staff_nav.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../widgets/connects_bottom_nav.dart';
import '../widgets/staff_drawer.dart';
import 'activity_screen.dart';
import 'analytics_screen.dart';
import 'announcements_screen.dart';
import 'calls_screen.dart';
import 'dashboard_screen.dart';
import 'holidays_screen.dart';
import 'leads_screen.dart';
import 'leaves_screen.dart';
import 'projects_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'staff_live_screen.dart';
import 'tasks_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final section = model.section;
    final data = model.staffSnapshot;
    final live = data != null;
    if (live) {
      final menu = StaffNav.menu(data);
      final selected = menu.any((item) => item.id == model.staffDestinationId)
          ? model.staffDestinationId
          : StaffNav.myWork.id;
      final current = menu.firstWhere((item) => item.id == selected);
      return ConnectsScaffold(
        scaffoldKey: _scaffoldKey,
        title: current.title,
        onMenu: () => _scaffoldKey.currentState?.openDrawer(),
        drawer: StaffDrawer(
          items: menu,
          selectedId: selected,
          onSelect: (id) {
            Navigator.pop(context);
            model.openStaff(id);
          },
          onSignOut: model.signOut,
        ),
        bottomNavigationBar: StaffBottomNav(
          items: StaffNav.shortcuts(menu),
          selectedId: selected,
          onSelect: model.openStaff,
        ),
        body: KeyedSubtree(
          key: ValueKey(selected),
          child: StaffLivePage(destinationId: selected),
        ),
      );
    }
    return ConnectsScaffold(
      scaffoldKey: _scaffoldKey,
      title: _sectionTitle(section, model.staffSnapshot?.groupBook ?? false),
      onMenu: () => _scaffoldKey.currentState?.openDrawer(),
      drawer: ConnectsDrawer(
        selected: section,
        onSelect: (next) {
          Navigator.pop(context);
          model.go(next);
        },
        onSignOut: model.signOut,
      ),
      floatingActionButton: sectionFloatingAction(context, model, section),
      bottomNavigationBar: ConnectsBottomNav(
        selected: section,
        onSelect: model.go,
      ),
      body: IndexedStack(
        index: section.index,
        children: const [
          DashboardScreen(),
          AnnouncementsScreen(),
          HolidaysScreen(),
          LeavesScreen(),
          CallsScreen(),
          LeadsScreen(),
          TasksScreen(),
          ProjectsScreen(),
          AnalyticsScreen(),
          ActivityScreen(),
          ReportsScreen(),
          SettingsScreen(),
        ],
      ),
    );
  }
}

String _sectionTitle(AppSection section, bool groupBook) {
  if (!groupBook) return section.title;
  return switch (section) {
    AppSection.calls => 'Calls',
    AppSection.leads => 'Leads',
    AppSection.tasks => 'Tasks',
    _ => section.title,
  };
}

Widget? sectionFloatingAction(
  BuildContext context,
  AppModel model,
  AppSection section,
) {
  return switch (section) {
    AppSection.leaves => FloatingActionButton.extended(
      heroTag: 'apply-leave',
      onPressed: () => showConnectsSheet(context, const ApplyLeaveForm()),
      icon: const Icon(Icons.add),
      label: const Text('Apply leave'),
    ),
    AppSection.calls => FloatingActionButton.extended(
      heroTag: 'add-call',
      onPressed: () => showConnectsSheet(context, const AddCallForm()),
      icon: const Icon(Icons.add),
      label: const Text('Add call'),
    ),
    AppSection.leads => FloatingActionButton.extended(
      heroTag: 'add-lead',
      onPressed: () => showConnectsSheet(context, const AddLeadForm()),
      icon: const Icon(Icons.add),
      label: const Text('Add lead'),
    ),
    AppSection.projects when model.openProjectId == null =>
      FloatingActionButton.extended(
        heroTag: 'add-project',
        onPressed: () => showConnectsSheet(context, const AddProjectForm()),
        icon: const Icon(Icons.add),
        label: const Text('Add project'),
      ),
    _ => null,
  };
}
