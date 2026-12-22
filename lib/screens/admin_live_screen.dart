import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import 'admin_announcements.dart';
import 'admin_birthdays.dart';
import 'admin_holidays.dart';
import 'admin_leaves.dart';
import 'admin_ase_dashboard.dart';
import 'admin_employees.dart';
import 'admin_ase_calls.dart';
import 'admin_ase_leads.dart';
import 'admin_ase_tasks.dart';
import 'admin_ase_reports.dart';
import 'admin_ase_activity.dart';
import 'admin_dashboard.dart';
import 'admin_group_calls.dart';
import 'admin_capital_calls.dart';
import 'admin_capital_loans.dart';
import 'admin_capital_services.dart';
import 'admin_capital_reports.dart';
import 'admin_capital_tasks.dart';
import 'admin_group_leads.dart';
import 'admin_group_analytics.dart';
import 'admin_group_tasks.dart';
import 'admin_group_projects.dart';
import 'admin_group_reports.dart';
import 'admin_unified_analytics.dart';
import 'admin_pending_users.dart';
import 'admin_companies.dart';
import 'admin_branding.dart';
import 'admin_settings.dart';

/// Admin pages filled from the live eswariconnects.com responses.
class AdminLivePage extends StatelessWidget {
  const AdminLivePage({super.key, required this.destinationId});

  final String destinationId;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final data = model.adminSnapshot;
    if (data == null) {
      return const SizedBox.shrink();
    }
    return switch (destinationId) {
      'dashboard' => AdminDashboard(data: data),
      'ase-dashboard' => AdminAseDashboard(data: data),
      'group-analytics' => AdminGroupAnalytics(
        load: (from, to) => model.groupConversion(from: from, to: to),
      ),
      'group-reports' => AdminGroupReports(
        people: data.peopleIn('Eswari Group'),
        leads: data.groupLeadRecords,
        tasks: data.groupTaskRecords,
        leaves: data.leaveRequests,
      ),
      'ase-reports' => AdminAseReports(
        people: data.peopleIn('ASE Technologies'),
        leaves: data.leaveRequests,
        leads: data.aseLeadCount,
        customers: data.aseCallCount,
        loadLeads: model.aseReportLeads,
        loadCustomers: model.aseReportCustomers,
      ),
      'capital-reports' => AdminCapitalReports(
        people: data.peopleIn('Eswari Capital'),
        customers: data.capitalCallCount,
        tasks: data.capitalTaskRecords,
        scoredTasks: data.groupTaskRecords,
        leaves: data.leaveRequests,
      ),
      'system-analytics' => AdminUnifiedAnalytics(
        load: model.unifiedAnalytics,
        loadSchedules: model.insightSchedules,
      ),
      'system-companies' => AdminCompanies(companies: data.companies),
      'system-branding' => AdminBranding(
        companies: data.companies,
        load: model.appBranding,
      ),
      'system-settings' => const AdminSettings(),
      'system-pending' => AdminPendingUsers(people: data.pendingUsers),
      'system-employees' => AdminEmployees(
        people: data.users,
        allCompanies: true,
      ),
      'ase-employees' => AdminEmployees(
        people: data.peopleIn('ASE Technologies'),
        companyId: 2,
      ),
      'group-employees' => AdminEmployees(
        people: data.peopleIn('Eswari Group'),
        companyId: 1,
      ),
      'capital-employees' => AdminEmployees(
        people: data.peopleIn('Eswari Capital'),
        companyId: 3,
      ),
      'common-announcements' => AdminAnnouncements(items: data.announcements),
      'common-birthdays' => AdminBirthdays(items: data.birthdays),
      'common-holidays' => AdminHolidays(items: data.holidayEvents),
      'common-leaves' => AdminLeaves(items: data.leaveRequests),
      'ase-calls' => AdminAseCalls(
        calls: data.aseCallRecords,
        total: data.aseCallCount,
        answered: data.aseAnswered,
        followUps: data.aseFollowUps,
        people: data.peopleIn('ASE Technologies'),
        loadPage: model.aseCalls,
        loadAnswered: model.aseAnsweredCount,
        loadFollowUps: model.aseFollowUpCount,
        loadDetail: model.aseCallDetail,
      ),
      'ase-leads' => AdminAseLeads(
        leads: data.aseLeadRecords,
        total: data.aseLeadCount,
        fresh: _leadStat(data, const ['new', 'new lead']),
        demos: _leadStat(data, const ['demo done']),
        presentations: _leadStat(data, const ['presentation']),
        quotations: _leadStat(data, const ['quotation']),
        loadPage: model.aseLeads,
        loadCounts: model.aseLeadCounts,
        loadCreators: model.aseLeadCreators,
        loadNotes: model.aseLeadNotes,
      ),
      'ase-tasks' => AdminAseTasks(
        tasks: data.aseTaskRecords,
        total: data.aseTaskCount,
      ),
      'ase-activity' => AdminAseActivity(
        entries: data.activityRecords,
        loadEntries: model.aseActivity,
      ),
      'group-activity' => AdminAseActivity(
        entries: data.groupActivityRecords,
        loadEntries: model.groupActivity,
      ),
      'capital-activity' => AdminAseActivity(
        entries: data.capitalActivityRecords,
        people: data.peopleIn('Eswari Capital'),
        loadEntries: model.capitalActivity,
      ),
      'group-calls' => AdminGroupCalls(
        calls: data.groupCallRecords,
        total: data.groupCallCount,
        people: data.peopleIn('Eswari Group'),
        loadBook: (onPage) => model.groupCallBook(onPage: onPage),
      ),
      'group-leads' => AdminGroupLeads(
        leads: data.groupLeadRecords,
        projects: data.projectRecords,
        people: data.peopleIn('Eswari Group'),
      ),
      'group-tasks' => AdminGroupTasks(
        tasks: data.groupTaskRecords,
        projects: data.projectRecords,
        people: data.peopleIn('Eswari Group'),
      ),
      'group-projects' => AdminGroupProjects(projects: data.projectRecords),
      'capital-calls' => AdminCapitalCalls(
        calls: data.capitalCallRecords,
        total: data.capitalCallCount,
        people: data.peopleIn('Eswari Capital'),
        loadBook: (onPage) => model.capitalCallBook(onPage: onPage),
      ),
      'capital-loans' => AdminCapitalLoans(
        loans: data.loanRecords,
        people: data.peopleIn('Eswari Capital'),
      ),
      'capital-services' => AdminCapitalServices(
        services: data.serviceRecords,
        people: data.peopleIn('Eswari Capital'),
      ),
      'capital-tasks' => AdminCapitalTasks(
        tasks: data.capitalTaskRecords,
        people: data.peopleIn('Eswari Capital'),
      ),
      _ => const _MessagePage(message: 'This page has no live feed yet.'),
    };
  }
}

class _CardPage extends StatefulWidget {
  const _CardPage({
    required this.total,
    required this.cards,
    this.empty = 'Nothing in this list.',
  });

  final int total;
  final List<AdminCard> cards;
  final String empty;

  @override
  State<_CardPage> createState() => _CardPageState();
}

class _CardPageState extends State<_CardPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final query = _query.text.trim().toLowerCase();
    final cards = query.isEmpty
        ? widget.cards
        : widget.cards
              .where((card) => card.searchText.contains(query))
              .toList();
    final loaded = widget.cards.length;
    final caption = widget.total > loaded
        ? 'Showing $loaded of ${_count(widget.total)}'
        : '$loaded records';
    return ConnectsPage(
      children: [
        Text(
          caption,
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        ConnectsTextField(
          hint: 'Search this list',
          controller: _query,
          onChanged: (_) => setState(() {}),
        ),
        if (cards.isEmpty)
          ConnectsCard(
            child: Text(
              widget.empty,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: colors.textSecondary,
              ),
            ),
          )
        else
          for (final card in cards) _RecordCard(card: card),
      ],
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.card});

  final AdminCard card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (card.imageUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: Image.network(
                  card.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                      ColoredBox(color: colors.raised),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        card.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (card.status.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      ConnectsStatusChip(
                        label: card.status,
                        color: _statusColor(colors, card.status),
                      ),
                    ],
                  ],
                ),
                if (card.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    card.subtitle,
                    style: TextStyle(fontSize: 12, color: colors.textSecondary),
                  ),
                ],
                if (card.detail.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    card.detail,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagePage extends StatelessWidget {
  const _MessagePage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsPage(
      children: [
        ConnectsCard(
          child: Text(
            message,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

int _leadStat(AdminSnapshot data, List<String> labels) {
  for (final stat in data.aseLeadStatuses) {
    if (labels.contains(stat.label.toLowerCase())) return stat.count;
  }
  return 0;
}

String _count(int value) {
  final text = value.abs().toString();
  final buffer = StringBuffer();
  if (value < 0) buffer.write('-');
  for (var index = 0; index < text.length; index++) {
    final remaining = text.length - index;
    if (index > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(text[index]);
  }
  return buffer.toString();
}

Color _statusColor(ConnectsColors colors, String status) {
  final value = status.toLowerCase();
  if (value == 'high' || value == 'urgent') return colors.danger;
  if (value == 'unread' ||
      value.contains('pending') ||
      value == 'new' ||
      value.contains('inquiry')) {
    return colors.warning;
  }
  if (value.contains('not answer') ||
      value.contains('not interested') ||
      value.contains('reject') ||
      value.contains('busy')) {
    return colors.danger;
  }
  if (value == 'medium') return colors.caution;
  if (value.contains('answer') ||
      value.contains('complet') ||
      value.contains('approv') ||
      value.contains('demo') ||
      value == 'hot' ||
      value == 'read') {
    return colors.success;
  }
  return colors.primaryText;
}
