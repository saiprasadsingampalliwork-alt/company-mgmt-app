import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../models/staff_nav.dart';
import '../state/app_model.dart';
import 'admin_ase_activity.dart';
import 'admin_ase_calls.dart';
import 'admin_ase_dashboard.dart';
import 'admin_ase_leads.dart';
import 'admin_ase_reports.dart';
import 'admin_ase_tasks.dart';
import 'admin_capital_calls.dart';
import 'admin_capital_loans.dart';
import 'admin_capital_reports.dart';
import 'admin_capital_services.dart';
import 'admin_capital_tasks.dart';
import 'admin_capital_tools.dart';
import 'admin_employees.dart';
import 'admin_group_analytics.dart';
import 'admin_group_calls.dart';
import 'admin_group_leads.dart';
import 'admin_group_projects.dart';
import 'admin_group_reports.dart';
import 'admin_group_tasks.dart';
import 'admin_holidays.dart';
import 'admin_leaves.dart';
import 'reference_pending_screen.dart';
import 'staff_work_screen.dart';

/// Company pages for a staff or manager sign-in.
class StaffLivePage extends StatelessWidget {
  const StaffLivePage({super.key, required this.destinationId});

  final String destinationId;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final data = model.staffSnapshot;
    if (data == null) return const SizedBox.shrink();
    final books = StaffBooks(data);
    final manager = books.manager;
    final people = manager
        ? data.peopleIn(data.companyName)
        : const <AdminPerson>[];
    return switch (destinationId) {
      'my-work' => StaffWorkScreen(data: data),
      'common-holidays' => AdminHolidays(items: data.holidayEvents),
      'common-leaves' => AdminLeaves(items: books.myLeaves, ownRequests: true),
      'ase-dashboard' => AdminAseDashboard(data: data),
      'ase-employees' => AdminEmployees(people: people),
      'group-employees' => AdminEmployees(people: people),
      'capital-employees' => AdminEmployees(people: people),
      'ase-calls' => AdminAseCalls(
        calls: books.aseCalls,
        total: manager ? data.aseCallCount : books.aseCalls.length,
        answered: manager
            ? data.aseAnswered
            : books.aseCalls.where((call) => call.status == 'answered').length,
        followUps: manager ? data.aseFollowUps : 0,
        people: people,
        loadPage: manager ? model.aseCalls : null,
        loadAnswered: manager ? model.aseAnsweredCount : null,
        loadFollowUps: manager ? model.aseFollowUpCount : null,
        loadDetail: manager ? model.aseCallDetail : null,
      ),
      'ase-leads' => AdminAseLeads(
        leads: books.aseLeads,
        total: manager ? data.aseLeadCount : books.aseLeads.length,
        fresh: manager
            ? _leadStat(data, const ['new', 'new lead'])
            : _countStatus(books.aseLeads, 'new'),
        demos: manager
            ? _leadStat(data, const ['demo done'])
            : _countStatus(books.aseLeads, 'demo_done'),
        presentations: manager
            ? _leadStat(data, const ['presentation'])
            : _countStatus(books.aseLeads, 'presentation'),
        quotations: manager
            ? _leadStat(data, const ['quotation'])
            : _countStatus(books.aseLeads, 'quotation'),
        loadPage: manager ? model.aseLeads : null,
        loadCounts: manager ? model.aseLeadCounts : null,
        loadCreators: manager ? model.aseLeadCreators : null,
        loadNotes: manager ? model.aseLeadNotes : null,
      ),
      'ase-tasks' => AdminAseTasks(
        tasks: books.aseTasks,
        total: manager ? data.aseTaskCount : books.aseTasks.length,
      ),
      'ase-reports' => AdminAseReports(
        people: people,
        leaves: books.leaves,
        leads: manager ? data.aseLeadCount : books.aseLeads.length,
        customers: manager ? data.aseCallCount : books.aseCalls.length,
        loadLeads: manager ? model.aseReportLeads : null,
        loadCustomers: manager ? model.aseReportCustomers : null,
      ),
      'ase-activity' => AdminAseActivity(
        entries: books.activity,
        loadEntries: manager ? model.aseActivity : null,
      ),
      'group-calls' => AdminGroupCalls(
        calls: books.groupCalls,
        total: manager ? data.groupCallCount : books.groupCalls.length,
        people: people,
        loadBook: manager
            ? (onPage) => model.groupCallBook(onPage: onPage)
            : null,
      ),
      'group-leads' => AdminGroupLeads(
        leads: books.groupLeads,
        projects: data.projectRecords,
        people: people,
      ),
      'group-analytics' => AdminGroupAnalytics(
        load: (from, to) => model.groupConversion(from: from, to: to),
      ),
      'group-tasks' => AdminGroupTasks(
        tasks: books.groupTasks,
        projects: data.projectRecords,
        people: people,
      ),
      'group-projects' => AdminGroupProjects(projects: data.projectRecords),
      'group-reports' => AdminGroupReports(
        people: people,
        leads: books.groupLeads,
        tasks: books.groupTasks,
        leaves: books.leaves,
      ),
      'group-activity' => AdminAseActivity(
        entries: books.activity,
        loadEntries: manager ? model.groupActivity : null,
      ),
      'capital-calls' => AdminCapitalCalls(
        calls: books.capitalCalls,
        total: manager ? data.capitalCallCount : books.capitalCalls.length,
        people: people,
        loadBook: manager
            ? (onPage) => model.capitalCallBook(onPage: onPage)
            : null,
      ),
      'capital-loans' => AdminCapitalLoans(loans: books.loans, people: people),
      'capital-services' => AdminCapitalServices(
        services: books.services,
        people: people,
      ),
      'capital-tasks' => AdminCapitalTasks(
        tasks: books.capitalTasks,
        people: people,
      ),
      'capital-tools' => const AdminCapitalTools(),
      'capital-reports' => AdminCapitalReports(
        people: people,
        customers: manager ? data.capitalCallCount : books.capitalCalls.length,
        tasks: books.capitalTasks,
        scoredTasks: books.groupTasks,
        leaves: books.leaves,
      ),
      'capital-activity' => AdminAseActivity(
        entries: books.activity,
        people: manager ? people : null,
        loadEntries: manager ? model.capitalActivity : null,
      ),
      _ => const ReferencePendingScreen(
        title: 'This screen',
        note: 'This account has no page for that item yet.',
      ),
    };
  }
}

int _leadStat(AdminSnapshot data, List<String> labels) {
  for (final stat in data.aseLeadStatuses) {
    if (labels.contains(stat.label.toLowerCase())) return stat.count;
  }
  return 0;
}

int _countStatus(List<AseLead> leads, String status) =>
    leads.where((lead) => lead.status == status).length;
