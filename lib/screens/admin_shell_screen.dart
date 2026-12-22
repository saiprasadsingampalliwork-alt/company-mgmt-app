import 'package:flutter/material.dart';

import '../models/admin_nav.dart';
import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../widgets/admin_drawer.dart';
import 'activity_screen.dart';
import 'analytics_screen.dart';
import 'announcements_screen.dart';
import 'calls_screen.dart';
import 'dashboard_screen.dart';
import 'holidays_screen.dart';
import 'leads_screen.dart';
import 'leaves_screen.dart';
import 'projects_screen.dart';
import 'admin_capital_tools.dart';
import 'admin_live_screen.dart';
import 'reference_pending_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'shell_screen.dart';
import 'tasks_screen.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final destination = AdminNav.find(model.adminDestinationId);
    final section = destination.section;
    final live = model.adminSnapshot != null;
    return ConnectsScaffold(
      scaffoldKey: _scaffoldKey,
      title: destination.title,
      onMenu: () => _scaffoldKey.currentState?.openDrawer(),
      drawer: AdminDrawer(
        selectedId: destination.id,
        onSelect: (id) {
          Navigator.pop(context);
          model.openAdmin(id);
        },
        onSignOut: model.signOut,
      ),
      floatingActionButton: live || section == null
          ? null
          : sectionFloatingAction(context, model, section),
      body: KeyedSubtree(
        key: ValueKey(destination.id),
        child: _page(destination, live),
      ),
    );
  }

  Widget _page(AdminDestination destination, bool live) {
    if (destination.id == 'capital-tools') return const AdminCapitalTools();
    const localPages = {'settings'};
    if (live && !localPages.contains(destination.id)) {
      return AdminLivePage(destinationId: destination.id);
    }
    final section = destination.section;
    if (section == null) {
      return ReferencePendingScreen(
        title: destination.label,
        note:
            destination.referenceNote ??
            'This admin screen still needs a design reference.',
      );
    }
    return switch (section) {
      AppSection.dashboard => const DashboardScreen(),
      AppSection.announcements => const AnnouncementsScreen(),
      AppSection.holidays => const HolidaysScreen(),
      AppSection.leaves => const LeavesScreen(),
      AppSection.calls => const CallsScreen(),
      AppSection.leads => const LeadsScreen(),
      AppSection.tasks => const TasksScreen(),
      AppSection.projects => const ProjectsScreen(),
      AppSection.analytics => const AnalyticsScreen(),
      AppSection.activity => const ActivityScreen(),
      AppSection.reports => const ReportsScreen(),
      AppSection.settings => const SettingsScreen(),
    };
  }
}
