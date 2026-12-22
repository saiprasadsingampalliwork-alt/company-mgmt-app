import 'package:flutter/material.dart';

import 'models.dart';

/// One row in the admin sidebar. [section] is an existing staff screen.
/// A null [section] means the page still needs a design reference.
class AdminDestination {
  const AdminDestination({
    required this.id,
    required this.label,
    required this.title,
    required this.icon,
    this.section,
    this.referenceNote,
  });

  final String id;
  final String label;
  final String title;
  final IconData icon;
  final AppSection? section;
  final String? referenceNote;

  bool get needsReference => section == null;
}

class AdminGroup {
  const AdminGroup({
    required this.id,
    required this.label,
    required this.items,
  });

  final String id;
  final String label;
  final List<AdminDestination> items;
}

/// Admin sidebar from the management console: shared pages, then each company.
class AdminNav {
  const AdminNav._();

  static const home = AdminDestination(
    id: 'dashboard',
    label: 'Dashboard',
    title: 'Dashboard',
    icon: Icons.grid_view_rounded,
    section: AppSection.dashboard,
  );

  static const settings = AdminDestination(
    id: 'settings',
    label: 'Settings',
    title: 'Settings',
    icon: Icons.settings_outlined,
    section: AppSection.settings,
  );

  static const groups = <AdminGroup>[
    AdminGroup(
      id: 'common',
      label: 'COMMON',
      items: [
        AdminDestination(
          id: 'common-announcements',
          label: 'Announcements',
          title: 'Announcement Management',
          icon: Icons.campaign_outlined,
          section: AppSection.announcements,
        ),
        AdminDestination(
          id: 'common-birthdays',
          label: 'Birthday Calendar',
          title: 'Birthday Calendar',
          icon: Icons.card_giftcard_outlined,
          referenceNote: 'A calendar of birthdays across the companies. The staff dashboard only lists the next few names.',
        ),
        AdminDestination(
          id: 'common-holidays',
          label: 'Holidays',
          title: 'Holiday Calendar',
          icon: Icons.calendar_today_outlined,
          section: AppSection.holidays,
        ),
        AdminDestination(
          id: 'common-leaves',
          label: 'Leaves',
          title: 'Leave Management',
          icon: Icons.event_note_outlined,
          section: AppSection.leaves,
        ),
      ],
    ),
    AdminGroup(
      id: 'ase',
      label: 'ASE TECHNOLOGIES',
      items: [
        AdminDestination(
          id: 'ase-dashboard',
          label: 'Dashboard',
          title: 'ASE Technologies Dashboard',
          icon: Icons.grid_view_rounded,
          section: AppSection.dashboard,
        ),
        AdminDestination(
          id: 'ase-employees',
          label: 'Employees',
          title: 'ASE Technologies — Employees',
          icon: Icons.people_outline,
          referenceNote: 'People who work at ASE Technologies.',
        ),
        AdminDestination(
          id: 'ase-calls',
          label: 'Calls',
          title: 'ASE Calls',
          icon: Icons.smartphone_outlined,
          section: AppSection.calls,
        ),
        AdminDestination(
          id: 'ase-leads',
          label: 'Leads',
          title: 'ASE Leads',
          icon: Icons.person_outline,
          section: AppSection.leads,
        ),
        AdminDestination(
          id: 'ase-tasks',
          label: 'Tasks',
          title: 'ASE Tasks',
          icon: Icons.assignment_outlined,
          section: AppSection.tasks,
        ),
        AdminDestination(
          id: 'ase-reports',
          label: 'Reports',
          title: 'ASE Reports',
          icon: Icons.insert_chart_outlined,
          section: AppSection.reports,
        ),
        AdminDestination(
          id: 'ase-activity',
          label: 'Activity',
          title: 'ASE Activity',
          icon: Icons.receipt_long_outlined,
          section: AppSection.activity,
        ),
      ],
    ),
    AdminGroup(
      id: 'group',
      label: 'ESWARI GROUP',
      items: [
        AdminDestination(
          id: 'group-employees',
          label: 'Employees',
          title: 'Eswari Group — Employees',
          icon: Icons.people_outline,
          referenceNote: 'People who work at Eswari Group.',
        ),
        AdminDestination(
          id: 'group-calls',
          label: 'Calls',
          title: 'Eswari Group — Calls',
          icon: Icons.smartphone_outlined,
          section: AppSection.calls,
        ),
        AdminDestination(
          id: 'group-leads',
          label: 'Leads',
          title: 'Eswari Group — Leads',
          icon: Icons.person_outline,
          section: AppSection.leads,
        ),
        AdminDestination(
          id: 'group-analytics',
          label: 'Conversion Analytics',
          title: 'Eswari Group — Conversion Analytics',
          icon: Icons.trending_up,
          section: AppSection.analytics,
        ),
        AdminDestination(
          id: 'group-tasks',
          label: 'Tasks',
          title: 'Eswari Group — Tasks',
          icon: Icons.assignment_outlined,
          section: AppSection.tasks,
        ),
        AdminDestination(
          id: 'group-projects',
          label: 'Projects',
          title: 'Eswari Group — Projects',
          icon: Icons.view_module_outlined,
          section: AppSection.projects,
        ),
        AdminDestination(
          id: 'group-reports',
          label: 'Reports',
          title: 'Eswari Group — Reports',
          icon: Icons.insert_chart_outlined,
          section: AppSection.reports,
        ),
        AdminDestination(
          id: 'group-activity',
          label: 'Activity',
          title: 'Eswari Group — Activity',
          icon: Icons.receipt_long_outlined,
          section: AppSection.activity,
        ),
      ],
    ),
    AdminGroup(
      id: 'capital',
      label: 'ESWARI CAPITAL',
      items: [
        AdminDestination(
          id: 'capital-employees',
          label: 'Employees',
          title: 'Eswari Capital — Employees',
          icon: Icons.people_outline,
          referenceNote: 'People who work at Eswari Capital.',
        ),
        AdminDestination(
          id: 'capital-calls',
          label: 'Calls',
          title: 'Eswari Capital — Calls',
          icon: Icons.smartphone_outlined,
          section: AppSection.calls,
        ),
        AdminDestination(
          id: 'capital-loans',
          label: 'Loans',
          title: 'Eswari Capital — Loans',
          icon: Icons.equalizer,
          referenceNote: 'The Eswari Capital loan book.',
        ),
        AdminDestination(
          id: 'capital-services',
          label: 'Services',
          title: 'Eswari Capital — Services',
          icon: Icons.description_outlined,
          referenceNote: 'Services offered by Eswari Capital.',
        ),
        AdminDestination(
          id: 'capital-tasks',
          label: 'Tasks',
          title: 'Eswari Capital — Tasks',
          icon: Icons.assignment_outlined,
          section: AppSection.tasks,
        ),
        AdminDestination(
          id: 'capital-tools',
          label: 'Tools',
          title: 'Eswari Capital · Tools',
          icon: Icons.calculate_outlined,
          referenceNote: 'Calculators and other tools for Eswari Capital.',
        ),
        AdminDestination(
          id: 'capital-reports',
          label: 'Reports',
          title: 'Eswari Capital — Reports',
          icon: Icons.insert_chart_outlined,
          section: AppSection.reports,
        ),
        AdminDestination(
          id: 'capital-activity',
          label: 'Activity',
          title: 'Eswari Capital — Activity',
          icon: Icons.receipt_long_outlined,
          section: AppSection.activity,
        ),
      ],
    ),
    AdminGroup(
      id: 'system',
      label: 'SYSTEM MANAGEMENT',
      items: [
        AdminDestination(
          id: 'system-analytics',
          label: 'Unified Analytics',
          title: 'System — Unified Analytics',
          icon: Icons.bar_chart,
          referenceNote: 'Numbers across all three companies. This is separate from Eswari Group conversion analytics.',
        ),
        AdminDestination(
          id: 'system-employees',
          label: 'Employees',
          title: 'System — Employees',
          icon: Icons.people_outline,
          referenceNote: 'Everyone across ASE Technologies, Eswari Group, and Eswari Capital.',
        ),
        AdminDestination(
          id: 'system-pending',
          label: 'Pending Users',
          title: 'System — Pending Users',
          icon: Icons.how_to_reg_outlined,
          referenceNote: 'New accounts waiting for an admin to approve them.',
        ),
        AdminDestination(
          id: 'system-companies',
          label: 'Companies',
          title: 'System — Companies',
          icon: Icons.apartment_outlined,
          referenceNote: 'ASE Technologies, Eswari Group, and Eswari Capital, and how each one is set up.',
        ),
        AdminDestination(
          id: 'system-branding',
          label: 'Branding',
          title: 'System — Branding',
          icon: Icons.auto_awesome_outlined,
          referenceNote: 'Logo, colours, and the name shown across the app.',
        ),
        AdminDestination(
          id: 'system-settings',
          label: 'Settings',
          title: 'System — Settings',
          icon: Icons.settings_outlined,
          section: AppSection.settings,
        ),
      ],
    ),
  ];

  static AdminDestination find(String id) {
    if (id == home.id) return home;
    if (id == settings.id) return settings;
    for (final group in groups) {
      for (final item in group.items) {
        if (item.id == id) return item;
      }
    }
    return home;
  }

  static String? groupIdOf(String destinationId) {
    for (final group in groups) {
      for (final item in group.items) {
        if (item.id == destinationId) return group.id;
      }
    }
    return null;
  }

  /// First admin row that opens this existing screen.
  static String? idForSection(AppSection section) {
    if (section == AppSection.dashboard) return home.id;
    for (final group in groups) {
      for (final item in group.items) {
        if (item.section == section) return item.id;
      }
    }
    if (settings.section == section) return settings.id;
    return null;
  }
}
