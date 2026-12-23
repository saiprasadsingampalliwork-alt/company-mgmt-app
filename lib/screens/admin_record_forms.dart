import 'package:flutter/material.dart';

import '../data/bulk_import.dart';
import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import 'admin_bulk_import.dart';
import 'admin_editor.dart';

export 'admin_editor.dart';

const _groupName = 'Eswari Group';
const _aseName = 'ASE Technologies';
const _capitalName = 'Eswari Capital';

const _callStatuses = [
  EditorChoice('pending', 'Pending'),
  EditorChoice('answered', 'Answered'),
  EditorChoice('not_answered', 'Not Answered'),
  EditorChoice('busy', 'Busy'),
  EditorChoice('not_interested', 'Not Interested'),
  EditorChoice('custom', 'Custom'),
];

const _holidayTypes = [
  EditorChoice('national', 'National'),
  EditorChoice('religious', 'Religious'),
  EditorChoice('company', 'Company'),
  EditorChoice('optional', 'Optional'),
];

const _leaveTypes = [
  EditorChoice('sick', 'Sick Leave'),
  EditorChoice('casual', 'Casual Leave'),
  EditorChoice('annual', 'Annual Leave'),
  EditorChoice('other', 'Other'),
];

const _leaveStatuses = [
  EditorChoice('pending', 'Pending'),
  EditorChoice('approved', 'Approved'),
  EditorChoice('rejected', 'Rejected'),
];

const _priorities = [
  EditorChoice('low', 'Low'),
  EditorChoice('medium', 'Medium'),
  EditorChoice('high', 'High'),
];

const _taskStatuses = [
  EditorChoice('in_progress', 'In Progress'),
  EditorChoice('site_visit', 'Site Visit'),
  EditorChoice('family_visit', 'Family Visit'),
  EditorChoice('perfect_family_visit', 'Perfect Family Visit'),
  EditorChoice('completed', 'Completed'),
  EditorChoice('rejected', 'Rejected'),
];

const _projectStatuses = [
  EditorChoice('pre_launch', 'Pre Launch'),
  EditorChoice('launch', 'Launch'),
  EditorChoice('under_construction', 'Under Construction'),
  EditorChoice('mid_stage', 'Mid Stage'),
  EditorChoice('ready_to_go', 'Ready to Move'),
];

const _projectTypes = [
  EditorChoice('apartment', 'Apartment'),
  EditorChoice('villa', 'Villa'),
  EditorChoice('house', 'House'),
  EditorChoice('plot', 'Plot'),
  EditorChoice('plots', 'Plots'),
];

const _interests = [
  EditorChoice('none', 'Not Decided'),
  EditorChoice('loan', 'Loan'),
  EditorChoice('gst', 'GST Service'),
  EditorChoice('msme', 'MSME Service'),
  EditorChoice('itr', 'Income Tax Filing'),
];

const _aseServices = [
  EditorChoice('seo', 'SEO'),
  EditorChoice('social_media', 'Social Media Marketing'),
  EditorChoice('content_marketing', 'Content Marketing'),
  EditorChoice('ppc', 'Pay-Per-Click Advertising'),
  EditorChoice('email_marketing', 'Email Marketing'),
  EditorChoice('web_design', 'Web Design & Development'),
  EditorChoice('branding', 'Branding & Design'),
  EditorChoice('analytics', 'Analytics & Reporting'),
  EditorChoice('influencer', 'Influencer Marketing'),
  EditorChoice('video_marketing', 'Video Marketing'),
  EditorChoice('school_management', 'School Management'),
  EditorChoice('custom', 'Custom/Other Services'),
];

const _roles = [
  EditorChoice('employee', 'Employee'),
  EditorChoice('manager', 'Manager'),
  EditorChoice('admin', 'Admin'),
];

const _leadStatuses = [
  EditorChoice('new', 'New'),
  EditorChoice('hot', 'Hot'),
  EditorChoice('warm', 'Warm'),
  EditorChoice('cold', 'Cold'),
  EditorChoice('not_interested', 'Not Interested'),
  EditorChoice('reminder', 'Reminder'),
];

const _bhkChoices = [
  EditorChoice('1', '1 BHK'),
  EditorChoice('2', '2 BHK'),
  EditorChoice('3', '3 BHK'),
  EditorChoice('4', '4 BHK'),
  EditorChoice('5+', '5+ BHK'),
];

const _groupLeadSources = [
  EditorChoice('website', 'Website'),
  EditorChoice('call', 'Phone Call'),
  EditorChoice('walk_in', 'Walk In'),
  EditorChoice('referral', 'Referral'),
  EditorChoice('customer_conversion', 'Customer Conversion'),
];

const _aseLeadStatuses = [
  EditorChoice('new', 'New Lead'),
  EditorChoice('demo_done', 'Demo Done'),
  EditorChoice('presentation', 'Presentation'),
  EditorChoice('quotation', 'Quotation'),
  EditorChoice('custom', 'Custom'),
];

const _aseLeadPriorities = [
  EditorChoice('low', 'Low'),
  EditorChoice('medium', 'Medium'),
  EditorChoice('high', 'High'),
  EditorChoice('urgent', 'Urgent'),
];

const _industries = [
  EditorChoice('technology', 'Technology'),
  EditorChoice('healthcare', 'Healthcare'),
  EditorChoice('finance', 'Finance'),
  EditorChoice('retail', 'Retail & E-commerce'),
  EditorChoice('real_estate', 'Real Estate'),
  EditorChoice('education', 'Education'),
  EditorChoice('hospitality', 'Hospitality & Tourism'),
  EditorChoice('manufacturing', 'Manufacturing'),
  EditorChoice('professional_services', 'Professional Services'),
  EditorChoice('non_profit', 'Non-Profit'),
  EditorChoice('automotive', 'Automotive'),
  EditorChoice('food_beverage', 'Food & Beverage'),
  EditorChoice('fashion', 'Fashion & Beauty'),
  EditorChoice('sports_fitness', 'Sports & Fitness'),
  EditorChoice('entertainment', 'Entertainment & Media'),
  EditorChoice('other', 'Other'),
];

const _requirementTypes = [
  EditorChoice('apartment', 'Apartment'),
  EditorChoice('villa', 'Villa'),
  EditorChoice('house', 'House'),
  EditorChoice('plot', 'Plot'),
];

const _convertPriorities = [
  EditorChoice('low', 'Low'),
  EditorChoice('medium', 'Medium'),
  EditorChoice('high', 'High'),
  EditorChoice('urgent', 'Urgent'),
];

Future<void> editHoliday(BuildContext context, [AdminHoliday? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add holiday' : 'Edit holiday',
    fields: [
      EditorField(
        key: 'company',
        label: 'Company',
        kind: EditorKind.company,
        initialId: item?.companyId,
        required: true,
      ),
      EditorField(
        key: 'name',
        label: 'Name',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'start_date',
        label: 'Start date',
        kind: EditorKind.date,
        initialDate: item?.start,
        required: true,
      ),
      EditorField(
        key: 'end_date',
        label: 'End date',
        kind: EditorKind.date,
        initialDate: item?.end ?? item?.start,
        required: true,
      ),
      EditorField(
        key: 'holiday_type',
        label: 'Type',
        kind: EditorKind.choice,
        initialText: item?.rawType.isNotEmpty == true
            ? item!.rawType
            : 'company',
        choices: _keeping(_holidayTypes, item?.rawType ?? ''),
        required: true,
      ),
      EditorField(
        key: 'description',
        label: 'Description',
        kind: EditorKind.lines,
        initialText: item?.description ?? '',
      ),
      EditorField(
        key: 'is_recurring',
        label: 'Repeats every year',
        kind: EditorKind.toggle,
        initialBool: item?.recurring ?? false,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/holidays/' : '/holidays/$id/',
        body: _compact({
          'company': values['company'],
          'name': values['name'],
          'start_date': values['start_date'],
          'end_date': values['end_date'],
          'holiday_type': values['holiday_type'],
          'description': values['description'],
          'is_recurring': values['is_recurring'],
        }),
      );
    },
  );
}

Future<void> deleteHoliday(BuildContext context, AdminHoliday item) {
  final id = item.id;
  if (id == null) return Future.value();
  return _delete(
    context,
    title: 'Delete ${item.name}?',
    path: '/holidays/$id/',
  );
}

Future<void> editLeave(
  BuildContext context, {
  AdminLeave? item,
  bool own = false,
}) {
  return showAdminEditor(
    context: context,
    title: item == null ? (own ? 'Apply leave' : 'Add leave') : 'Edit leave',
    fields: [
      if (!own)
        EditorField(
          key: 'user',
          label: 'Employee',
          kind: EditorKind.person,
          initialId: item?.userId,
          required: true,
        ),
      EditorField(
        key: 'leave_type',
        label: 'Type',
        kind: EditorKind.choice,
        initialText: item?.rawType.isNotEmpty == true
            ? item!.rawType
            : 'casual',
        choices: _keeping(_leaveTypes, item?.rawType ?? ''),
        required: true,
      ),
      EditorField(
        key: 'start_date',
        label: 'Start date',
        kind: EditorKind.date,
        initialDate: item?.start,
        required: true,
      ),
      EditorField(
        key: 'end_date',
        label: 'End date',
        kind: EditorKind.date,
        initialDate: item?.end ?? item?.start,
        required: true,
      ),
      EditorField(
        key: 'reason',
        label: 'Reason',
        kind: EditorKind.lines,
        initialText: item?.reason ?? '',
        required: true,
      ),
      if (!own)
        EditorField(
          key: 'status',
          label: 'Status',
          kind: EditorKind.choice,
          initialText: item?.rawStatus.isNotEmpty == true
              ? item!.rawStatus
              : 'pending',
          choices: _keeping(_leaveStatuses, item?.rawStatus ?? ''),
          required: true,
        ),
    ],
    onSave: (values) {
      final id = item?.id;
      final body = own
          ? _compact({
              'leave_type': values['leave_type'],
              'start_date': values['start_date'],
              'end_date': values['end_date'],
              'reason': values['reason'],
              if (id == null) 'status': 'pending',
            })
          : _compact({
              'user': values['user'],
              'leave_type': values['leave_type'],
              'start_date': values['start_date'],
              'end_date': values['end_date'],
              'reason': values['reason'],
              'status': values['status'],
            });
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/leaves/' : '/leaves/$id/',
        body: body,
      );
    },
  );
}

Future<void> approveLeave(BuildContext context, AdminLeave item) {
  final id = item.id;
  if (id == null) return Future.value();
  return _act(context, method: 'PATCH', path: '/leaves/$id/approve/');
}

Future<void> rejectLeave(BuildContext context, AdminLeave item) async {
  final id = item.id;
  if (id == null) return;
  final reason = await _ask(context, title: 'Reject leave', label: 'Reason');
  if (reason == null || !context.mounted) return;
  await _act(
    context,
    method: 'PATCH',
    path: '/leaves/$id/reject/',
    body: _compact({'rejection_reason': reason}),
  );
}

Future<void> deleteLeave(BuildContext context, AdminLeave item) {
  final id = item.id;
  if (id == null) return Future.value();
  return _delete(context, title: 'Delete this leave?', path: '/leaves/$id/');
}

Future<void> editBirthday(BuildContext context, [AdminBirthday? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add birthday' : 'Edit birthday',
    fields: [
      EditorField(
        key: 'employee',
        label: 'Employee',
        kind: EditorKind.person,
        initialId: item?.employeeId,
        required: true,
      ),
      EditorField(
        key: 'birth_date',
        label: 'Birth date',
        kind: EditorKind.date,
        initialDate: item?.birthDate,
        required: true,
      ),
      EditorField(
        key: 'show_age',
        label: 'Show age',
        kind: EditorKind.toggle,
        initialBool: item?.showAge ?? false,
      ),
      EditorField(
        key: 'announce_birthday',
        label: 'Announce birthday',
        kind: EditorKind.toggle,
        initialBool: item?.announce ?? true,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/birthdays/' : '/birthdays/$id/',
        body: {
          'employee': values['employee'],
          'birth_date': values['birth_date'],
          'show_age': values['show_age'],
          'announce_birthday': values['announce_birthday'],
        },
      );
    },
  );
}

Future<void> deleteBirthday(BuildContext context, AdminBirthday item) {
  final id = item.id;
  if (id == null) return Future.value();
  return _delete(
    context,
    title: 'Delete ${item.name}\'s birthday?',
    path: '/birthdays/$id/',
  );
}

Future<void> editGroupCall(BuildContext context, [GroupCall? item]) {
  final self = _employeeId(context);
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add call' : 'Edit call',
    fields: [
      EditorField(
        key: 'phone',
        label: 'Phone Number',
        hint: 'Enter phone number',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(
        key: 'name',
        label: 'Name',
        hint: 'Enter contact name',
        initialText: item?.name ?? '',
        optional: true,
      ),
      EditorField(
        key: 'call_status',
        label: 'Call Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true ? item!.status : 'pending',
        choices: _keeping(_callStatuses, item?.status ?? ''),
        required: true,
      ),
      if (self == null)
        EditorField(
          key: 'assigned_to',
          label: 'Assign to Employee',
          kind: EditorKind.person,
          companyName: _groupName,
          initialId: item?.assigneeId,
          placeholder: 'No assignment',
        ),
      EditorField(
        key: 'scheduled_date',
        label: 'Scheduled Call Date',
        kind: EditorKind.date,
        initialDate: item?.scheduledAt,
        optional: true,
        placeholder: 'Pick a date',
      ),
      EditorField(
        key: 'notes',
        label: 'Notes',
        kind: EditorKind.lines,
        hint: 'Add any notes about this call...',
        initialText: item?.notes ?? '',
        optional: true,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/customers/' : '/customers/$id/',
        body: _compact({
          'company': 1,
          'name': values['name'],
          'phone': values['phone'],
          'call_status': values['call_status'],
          'assigned_to': values['assigned_to'] ?? (id == null ? self : null),
          'scheduled_date': values['scheduled_date'],
          'notes': values['notes'],
        }),
      );
    },
  );
}

Future<void> deleteGroupCall(BuildContext context, GroupCall item) {
  return _delete(
    context,
    title: 'Delete this call?',
    path: '/customers/${item.id}/',
  );
}

Future<void> convertGroupCall(BuildContext context, GroupCall item) {
  if (item.converted) return Future.value();
  return showAdminEditor(
    context: context,
    title: 'Convert to lead',
    fields: [
      EditorField(key: 'email', label: 'Email'),
      EditorField(key: 'address', label: 'Address'),
      EditorField(
        key: 'requirement_type',
        label: 'Requirement',
        kind: EditorKind.choice,
        initialText: 'apartment',
        choices: _requirementTypes,
        required: true,
      ),
      EditorField(
        key: 'bhk_requirement',
        label: 'BHK',
        kind: EditorKind.choice,
        initialText: '2',
        choices: _bhkChoices,
        required: true,
      ),
      EditorField(
        key: 'budget_min',
        label: 'Minimum budget',
        kind: EditorKind.number,
      ),
      EditorField(
        key: 'budget_max',
        label: 'Maximum budget',
        kind: EditorKind.number,
      ),
      EditorField(key: 'preferred_location', label: 'Preferred location'),
      EditorField(
        key: 'status',
        label: 'Status',
        kind: EditorKind.choice,
        initialText: 'new',
        choices: _leadStatuses,
        required: true,
      ),
      EditorField(
        key: 'follow_up_date',
        label: 'Follow-up date',
        kind: EditorKind.date,
      ),
    ],
    onSave: (values) {
      final money = _moneyBody(values, const ['budget_min', 'budget_max']);
      if (money is String) return Future.value(money);
      return _write(
        context,
        method: 'POST',
        path: '/customers/${item.id}/convert-to-lead/',
        body: _compact({
          'email': values['email'],
          'address': values['address'],
          'requirement_type': values['requirement_type'],
          'bhk_requirement': values['bhk_requirement'],
          'preferred_location': values['preferred_location'],
          'status': values['status'],
          'follow_up_date': values['follow_up_date'],
          ...(money as Map<String, dynamic>),
        }),
      );
    },
  );
}

Future<void> editGroupLead(BuildContext context, [GroupLead? item]) {
  final scope = AppScope.of(context);
  final self = _employeeId(context);
  final projects =
      scope.adminSnapshot?.projectRecords ??
      scope.staffSnapshot?.projectRecords ??
      const <GroupProject>[];
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add lead' : 'Edit lead',
    fields: [
      EditorField(
        key: 'name',
        label: 'Full Name',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'phone',
        label: 'Phone Number',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(
        key: 'email',
        label: 'Email Address',
        initialText: item?.email ?? '',
      ),
      EditorField(
        key: 'source',
        label: 'Lead Source',
        kind: EditorKind.choice,
        initialText: item?.source.isNotEmpty == true ? item!.source : 'website',
        choices: _keeping(_groupLeadSources, item?.source ?? ''),
        required: true,
      ),
      if (self == null)
        EditorField(
          key: 'assigned_to',
          label: 'Assign to Employee/Manager',
          kind: EditorKind.person,
          companyName: _groupName,
          initialId: item?.assigneeId,
          placeholder: 'Assigned to you',
          hint: 'By default, leads are assigned to you. You can change the assignment to any employee or manager.',
        ),
      EditorField(
        key: 'assigned_projects',
        label: 'Assigned Projects',
        kind: EditorKind.checks,
        hint: projects.isEmpty
            ? 'No projects are available yet.'
            : 'Select one or more projects to assign to this lead (optional)',
        choices: [
          for (final project in projects)
            EditorChoice('${project.id}', _projectChoice(project)),
        ],
        initialItems: [
          for (final id in item?.projectIds ?? const <int>[]) '$id',
        ],
      ),
      EditorField(
        key: 'address',
        label: 'Address',
        initialText: item?.address ?? '',
      ),
      EditorField(
        key: 'requirement_type',
        label: 'Requirement Type',
        kind: EditorKind.choice,
        initialText: item?.requirementType.isNotEmpty == true
            ? item!.requirementType
            : 'apartment',
        choices: _keeping(_requirementTypes, item?.requirementType ?? ''),
        required: true,
      ),
      EditorField(
        key: 'bhk_requirement',
        label: 'BHK Requirement',
        kind: EditorKind.choice,
        initialText: item?.bhk.isNotEmpty == true ? item!.bhk : '2',
        choices: _keeping(_bhkChoices, item?.bhk ?? ''),
        required: true,
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true ? item!.status : 'new',
        choices: _keeping(_leadStatuses, item?.status ?? ''),
        required: true,
      ),
      EditorField(
        key: 'budget_min',
        label: 'Minimum Budget (\$)',
        kind: EditorKind.number,
        initialText: item == null ? '0' : '${item.budgetMin}',
      ),
      EditorField(
        key: 'budget_max',
        label: 'Maximum Budget (\$)',
        kind: EditorKind.number,
        initialText: item == null ? '0' : '${item.budgetMax}',
      ),
      EditorField(
        key: 'preferred_location',
        label: 'Preferred Location',
        initialText: item?.location ?? '',
      ),
      EditorField(
        key: 'follow_up_date',
        label: 'Follow-up Date',
        kind: EditorKind.date,
        initialDate: item?.followUp,
        placeholder: 'Pick a date',
      ),
      EditorField(
        key: 'description',
        label: 'Description / Notes',
        kind: EditorKind.lines,
        initialText: item?.description ?? '',
      ),
    ],
    onSave: (values) {
      final money = _moneyBody(values, const ['budget_min', 'budget_max']);
      if (money is String) return Future.value(money);
      final projectIds = [
        for (final id in values['assigned_projects'] as List? ?? const [])
          int.tryParse('$id'),
      ].whereType<int>().toList();
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/leads/' : '/leads/$id/',
        body: _compact({
          'company': 1,
          ...(money as Map<String, dynamic>),
          'name': values['name'],
          'phone': values['phone'],
          'email': values['email'],
          'address': values['address'],
          'requirement_type': values['requirement_type'],
          'bhk_requirement': values['bhk_requirement'],
          'preferred_location': values['preferred_location'],
          'status': values['status'],
          'source': values['source'],
          'description': values['description'],
          'follow_up_date': values['follow_up_date'],
          'assigned_to': values['assigned_to'] ?? (id == null ? self : null),
          'assigned_projects': projectIds,
        }),
      );
    },
  );
}

Future<void> deleteGroupLead(BuildContext context, GroupLead item) {
  return _delete(
    context,
    title: 'Delete this lead?',
    path: '/leads/${item.id}/',
  );
}

Future<void> convertGroupLead(BuildContext context, GroupLead item) {
  if (item.converted) return Future.value();
  final scope = AppScope.of(context);
  final self = _employeeId(context);
  final projects =
      scope.adminSnapshot?.projectRecords ??
      scope.staffSnapshot?.projectRecords ??
      const <GroupProject>[];
  return showAdminEditor(
    context: context,
    title: 'Convert to task',
    fields: [
      EditorField(
        key: 'title',
        label: 'Title',
        initialText: item.name,
        required: true,
      ),
      EditorField(
        key: 'description',
        label: 'Description',
        kind: EditorKind.lines,
        initialText: item.description,
      ),
      EditorField(
        key: 'priority',
        label: 'Priority',
        kind: EditorKind.choice,
        choices: _convertPriorities,
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        kind: EditorKind.choice,
        choices: _taskStatuses,
      ),
      EditorField(
        key: 'due_date',
        label: 'Due date',
        kind: EditorKind.date,
        initialDate: item.followUp,
      ),
      if (self == null)
        EditorField(
          key: 'assigned_to_id',
          label: 'Assigned to',
          kind: EditorKind.person,
          companyName: _groupName,
          initialId: item.assigneeId,
        ),
      if (projects.isNotEmpty)
        EditorField(
          key: 'project_id',
          label: 'Project',
          kind: EditorKind.choice,
          choices: [
            for (final project in projects)
              EditorChoice('${project.id}', project.name),
          ],
        ),
    ],
    onSave: (values) {
      return _write(
        context,
        method: 'POST',
        path: '/leads/${item.id}/convert-to-task/',
        body: _compact({
          'title': values['title'],
          'description': values['description'],
          'priority': values['priority'],
          'status': values['status'],
          'due_date': values['due_date'],
          'assigned_to_id': values['assigned_to_id'] ?? self,
          'project_id': int.tryParse('${values['project_id'] ?? ''}'),
        }),
      );
    },
  );
}

Future<void> editGroupTask(BuildContext context, [GroupTask? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add task' : 'Edit task',
    fields: [
      EditorField(
        key: 'title',
        label: 'Title',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'description',
        label: 'Description',
        kind: EditorKind.lines,
        initialText: item?.description ?? '',
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true
            ? item!.status
            : 'in_progress',
        choices: _keeping(_taskStatuses, item?.status ?? ''),
        required: true,
      ),
      EditorField(
        key: 'priority',
        label: 'Priority',
        kind: EditorKind.choice,
        choices: _priorities,
      ),
      EditorField(
        key: 'due_date',
        label: 'Due date',
        kind: EditorKind.date,
        initialDate: item?.visitDate,
      ),
      EditorField(
        key: 'assigned_to',
        label: 'Assigned to',
        kind: EditorKind.person,
        companyName: _groupName,
        initialId: item?.assigneeId,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/tasks/' : '/tasks/$id/',
        body: _compact({
          'company': 1,
          'title': values['title'],
          'description': values['description'],
          'status': values['status'],
          'priority': values['priority'],
          'due_date': values['due_date'],
          'assigned_to': values['assigned_to'],
          if (item?.projectId != null) 'project': item!.projectId,
        }),
      );
    },
  );
}

Future<void> deleteGroupTask(BuildContext context, GroupTask item) {
  return _delete(
    context,
    title: 'Delete this task?',
    path: '/tasks/${item.id}/',
  );
}

Future<void> editProject(BuildContext context, [GroupProject? item]) {
  final adding = item == null;
  return showAdminEditor(
    context: context,
    title: adding ? 'Add project' : 'Edit project',
    fields: [
      EditorField(
        key: 'coverImage',
        label: 'Cover image',
        hint: 'Main project image for display',
        kind: EditorKind.upload,
        uploadPath: '/projects/upload_cover_image/',
        initialText: item?.coverUrl ?? '',
      ),
      EditorField(
        key: 'blueprintImage',
        label: 'Blueprint image',
        hint: 'Architectural plan or blueprint',
        kind: EditorKind.upload,
        uploadPath: '/projects/upload_blueprint_image/',
        initialText: item?.blueprintUrl ?? '',
      ),
      EditorField(
        key: 'name',
        label: 'Project name',
        hint: 'e.g., Skyline Towers',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'location',
        label: 'Location',
        hint: 'e.g., Downtown Financial District',
        initialText: item?.location ?? '',
        required: true,
      ),
      EditorField(
        key: 'type',
        label: 'Property type',
        kind: EditorKind.choice,
        initialText: item?.type.isNotEmpty == true ? item!.type : 'apartment',
        choices: _keeping(_projectTypes, item?.type ?? ''),
        required: true,
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true
            ? item!.status
            : 'pre_launch',
        choices: _keeping(_projectStatuses, item?.status ?? ''),
      ),
      EditorField(
        key: 'towerDetails',
        label: 'Tower / building details',
        hint: 'e.g., 3 towers, 45 floors each',
        initialText: item?.towerDetails ?? '',
      ),
      EditorField(
        key: 'priceMin',
        label: 'Minimum price (₹)',
        hint: 'e.g., 4500000',
        kind: EditorKind.number,
        initialText: _money(item?.priceMin),
        required: true,
      ),
      EditorField(
        key: 'priceMax',
        label: 'Maximum price (₹)',
        hint: 'e.g., 12000000',
        kind: EditorKind.number,
        initialText: _money(item?.priceMax),
        required: true,
      ),
      EditorField(
        key: 'launchDate',
        label: 'Launch date',
        kind: EditorKind.date,
        initialDate: item?.launchDate,
        required: true,
      ),
      EditorField(
        key: 'possessionDate',
        label: 'Possession date',
        kind: EditorKind.date,
        initialDate: item?.possessionDate,
      ),
      EditorField(
        key: 'description',
        label: 'Description',
        hint: 'Describe the project features, highlights, and unique selling points',
        kind: EditorKind.lines,
        initialText: item?.description ?? '',
      ),
      EditorField(
        key: 'amenities',
        label: 'Amenities',
        hint: 'Add amenity (e.g., Swimming Pool)',
        kind: EditorKind.tags,
        initialItems: item?.amenities ?? const [],
      ),
      EditorField(
        key: 'nearbyLandmarks',
        label: 'Nearby landmarks',
        hint: 'Add landmark (e.g., Central Mall)',
        kind: EditorKind.tags,
        initialItems: item?.landmarks ?? const [],
      ),
      EditorField(
        key: 'availability',
        label: 'Flat availability',
        hint: 'e.g., Floor 1: 101-East-2BHK-Available',
        kind: EditorKind.lines,
        initialText: item?.availability ?? '',
      ),
    ],
    onSave: (values) {
      final cover = _imageUrl(values['coverImage'], 'Cover image URL');
      if (cover is String) return Future.value(cover);
      final blueprint = _imageUrl(
        values['blueprintImage'],
        'Blueprint image URL',
      );
      if (blueprint is String) return Future.value(blueprint);
      final money = _moneyBody(values, const ['priceMin', 'priceMax']);
      if (money is String) return Future.value(money);
      final prices = money as Map<String, dynamic>;
      final min = prices['priceMin'];
      final max = prices['priceMax'];
      if (min is num && max is num && max < min) {
        return Future.value('Maximum price should be at least the minimum.');
      }
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/projects/' : '/projects/$id/',
        body: _compact({
          'company': 1,
          'name': values['name'],
          'location': values['location'],
          'type': values['type'],
          'status': values['status'],
          'description': values['description'],
          'towerDetails': values['towerDetails'],
          'availability': values['availability'],
          'launchDate': values['launchDate'],
          'possessionDate': values['possessionDate'],
          'coverImage': values['coverImage'],
          'blueprintImage': values['blueprintImage'],
          'amenities': values['amenities'],
          'nearbyLandmarks': values['nearbyLandmarks'],
          ...prices,
        }),
      );
    },
  );
}

Object? _imageUrl(Object? raw, String label) {
  final value = raw is String ? raw.trim() : '';
  if (value.isEmpty) return null;
  if (value.startsWith('http://') || value.startsWith('https://')) return null;
  return '$label needs a link that starts with http.';
}

Future<void> deleteProject(BuildContext context, GroupProject item) {
  return _delete(
    context,
    title: 'Delete ${item.name}?',
    path: '/projects/${item.id}/',
  );
}

Future<void> editAseCall(BuildContext context, [AseCall? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add call' : 'Edit call',
    fields: [
      EditorField(
        key: 'name',
        label: 'Contact Name',
        initialText: item?.name ?? '',
      ),
      EditorField(
        key: 'company_name',
        label: 'Company Name',
        hint: "Enter contact's company name...",
        initialText: item?.companyName ?? '',
      ),
      EditorField(
        key: 'phone',
        label: 'Phone Number',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(key: 'email', label: 'Email', initialText: item?.email ?? ''),
      EditorField(
        key: 'call_status',
        label: 'Call Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true ? item!.status : 'pending',
        choices: _keeping(_callStatuses, item?.status ?? ''),
        required: true,
      ),
      EditorField(
        key: 'scheduled_date',
        label: 'Follow-up Date (IST)',
        kind: EditorKind.date,
        withTime: true,
        initialDate: item?.scheduledAt,
        hint: 'Set when you plan to follow up with this customer (India Standard Time)',
      ),
      EditorField(
        key: 'service_interests',
        label: 'Service Interests',
        kind: EditorKind.checks,
        hint: 'Select the digital marketing services this customer is interested in.',
        choices: _aseServices,
        initialItems: item?.serviceCodes ?? const [],
        initialText: item?.customServices ?? '',
      ),
      EditorField(
        key: 'notes',
        label: 'Notes',
        kind: EditorKind.lines,
        hint: 'Call notes and comments...',
        initialText: item?.notes ?? '',
        maxLength: 500,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      final interests = [
        for (final interest in values['service_interests'] as List? ?? const [])
          '$interest',
      ];
      final custom = interests.contains('custom')
          ? '${values['service_interests__custom'] ?? ''}'.trim()
          : '';
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/ase/customers/' : '/ase/customers/$id/',
        body: _compact({
          'company': 2,
          'name': values['name'],
          'company_name': values['company_name'],
          'phone': values['phone'],
          'email': values['email'],
          'call_status': values['call_status'],
          'scheduled_date': values['scheduled_date'],
          'service_interests': interests,
          'custom_services': custom,
          'assigned_to': id == null ? _employeeId(context) : null,
          'notes': values['notes'],
        }),
      );
    },
  );
}

Future<void> deleteAseCall(BuildContext context, AseCall item) {
  return _delete(
    context,
    title: 'Delete this call?',
    path: '/ase/customers/${item.id}/',
  );
}

Future<void> editAseLead(BuildContext context, [AseLead? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add lead' : 'Edit lead',
    fields: [
      const EditorField(
        key: 'basic',
        label: 'Basic Information',
        kind: EditorKind.heading,
      ),
      EditorField(
        key: 'company_name',
        label: 'Company Name',
        initialText: item?.company ?? '',
        required: true,
      ),
      EditorField(
        key: 'contact_person',
        label: 'Contact Person',
        initialText: item?.contact ?? '',
        required: true,
      ),
      EditorField(
        key: 'email',
        label: 'Email',
        hint: 'Optional',
        initialText: item?.email ?? '',
      ),
      EditorField(
        key: 'phone',
        label: 'Phone',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(
        key: 'website',
        label: 'Website',
        hint: 'https://example.com',
        initialText: item?.website ?? '',
      ),
      const EditorField(
        key: 'business',
        label: 'Business Information',
        kind: EditorKind.heading,
      ),
      EditorField(
        key: 'industry',
        label: 'Industry',
        kind: EditorKind.choice,
        initialText: item?.industry.isNotEmpty == true
            ? item!.industry
            : 'technology',
        choices: _keeping(_industries, item?.industry ?? ''),
        required: true,
      ),
      EditorField(
        key: 'company_size',
        label: 'Company Size',
        hint: 'e.g., 10–50 employees',
        initialText: item?.companySize ?? '',
      ),
      EditorField(
        key: 'annual_revenue',
        label: 'Annual Revenue',
        hint: 'e.g., ₹1–5 Crores',
        initialText: item?.revenue ?? '',
      ),
      EditorField(
        key: 'service_interests',
        label: 'Service Interests',
        kind: EditorKind.checks,
        choices: _aseServices,
        initialItems: item?.serviceCodes ?? const [],
        initialText: item?.customServices ?? '',
        required: true,
      ),
      const EditorField(
        key: 'marketing',
        label: 'Marketing Information',
        kind: EditorKind.heading,
      ),
      EditorField(
        key: 'budget_amount',
        label: 'Budget Amount',
        hint: 'e.g., ₹2,00,000 per month',
        initialText: item?.budgetRaw ?? '',
      ),
      EditorField(
        key: 'current_marketing_spend',
        label: 'Current Marketing Spend',
        hint: 'e.g., ₹50,000 per month',
        initialText: item?.spend ?? '',
      ),
      EditorField(
        key: 'current_seo_agency',
        label: 'Current SEO Agency',
        hint: 'Current agency name (if any)',
        initialText: item?.seoAgency ?? '',
      ),
      EditorField(
        key: 'lead_source',
        label: 'Lead Source',
        hint: 'e.g., Website, Referral, Cold Call',
        initialText: item?.source ?? '',
      ),
      EditorField(
        key: 'has_website',
        label: 'Has existing website',
        kind: EditorKind.toggle,
        initialBool: item?.hasWebsite ?? false,
      ),
      EditorField(
        key: 'has_social_media',
        label: 'Has social media presence',
        kind: EditorKind.toggle,
        initialBool: item?.hasSocial ?? false,
      ),
      EditorField(
        key: 'marketing_goals',
        label: 'Marketing Goals',
        kind: EditorKind.lines,
        hint: 'Describe their marketing goals and objectives...',
        initialText: item?.goals ?? '',
      ),
      const EditorField(
        key: 'management',
        label: 'Lead Management',
        kind: EditorKind.heading,
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true ? item!.status : 'new',
        choices: _keeping(_aseLeadStatuses, item?.status ?? ''),
        required: true,
      ),
      EditorField(
        key: 'priority',
        label: 'Priority',
        kind: EditorKind.choice,
        initialText: item?.priority.isNotEmpty == true
            ? item!.priority
            : 'medium',
        choices: _keeping(_aseLeadPriorities, item?.priority ?? ''),
        required: true,
      ),
      const EditorField(
        key: 'dates',
        label: 'Important Dates',
        kind: EditorKind.heading,
      ),
      EditorField(
        key: 'first_contact_date',
        label: 'First Contact Date',
        kind: EditorKind.date,
        withTime: true,
        optional: true,
        placeholder: 'dd/mm/yyyy',
        initialDate: item?.firstContact,
      ),
      EditorField(
        key: 'next_follow_up',
        label: 'Next Follow Up',
        kind: EditorKind.date,
        withTime: true,
        optional: true,
        placeholder: 'dd/mm/yyyy',
        initialDate: item?.followUp,
      ),
      const EditorField(
        key: 'financial',
        label: 'Financial Information',
        kind: EditorKind.heading,
      ),
      EditorField(
        key: 'estimated_project_value',
        label: 'Estimated Project Value (₹)',
        kind: EditorKind.number,
        hint: 'e.g., 500000',
        initialText: item?.projectValueRaw ?? '',
      ),
      EditorField(
        key: 'monthly_retainer',
        label: 'Monthly Retainer (₹)',
        kind: EditorKind.number,
        hint: 'e.g., 50000',
        initialText: item?.retainerRaw ?? '',
      ),
      EditorField(
        key: 'notes',
        label: 'Notes',
        kind: EditorKind.lines,
        hint: 'Additional notes and comments...',
        initialText: item?.notes ?? '',
      ),
    ],
    onSave: (values) {
      final money = _moneyBody(values, const [
        'estimated_project_value',
        'monthly_retainer',
      ]);
      if (money is String) return Future.value(money);
      final interests = [
        for (final interest in values['service_interests'] as List? ?? const [])
          '$interest',
      ];
      final custom = interests.contains('custom')
          ? '${values['service_interests__custom'] ?? ''}'.trim()
          : '';
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/ase-leads/' : '/ase-leads/$id/',
        body: _compact({
          'company': 2,
          'company_name': values['company_name'],
          'contact_person': values['contact_person'],
          'email': values['email'],
          'phone': values['phone'],
          'website': values['website'],
          'industry': values['industry'],
          'company_size': values['company_size'],
          'annual_revenue': values['annual_revenue'],
          'service_interests': interests,
          'custom_services': custom,
          'budget_amount': values['budget_amount'],
          'current_marketing_spend': values['current_marketing_spend'],
          'current_seo_agency': values['current_seo_agency'],
          'lead_source': values['lead_source'],
          'has_website': values['has_website'] == true,
          'has_social_media': values['has_social_media'] == true,
          'marketing_goals': values['marketing_goals'],
          'status': values['status'],
          'priority': values['priority'],
          'first_contact_date': values['first_contact_date'],
          'next_follow_up': values['next_follow_up'],
          ...(money as Map<String, dynamic>),
          'assigned_to': id == null ? _employeeId(context) : null,
          'notes': values['notes'],
        }),
      );
    },
  );
}

Future<void> deleteAseLead(BuildContext context, AseLead item) {
  return _delete(
    context,
    title: 'Delete this lead?',
    path: '/ase-leads/${item.id}/',
  );
}

Future<void> editAseTask(BuildContext context, [AseTask? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add task' : 'Edit task',
    fields: [
      EditorField(
        key: 'title',
        label: 'Title',
        initialText: item?.title ?? '',
        required: true,
      ),
      EditorField(
        key: 'description',
        label: 'Description',
        kind: EditorKind.lines,
        initialText: item?.description ?? '',
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        initialText: item?.status ?? '',
      ),
      EditorField(
        key: 'priority',
        label: 'Priority',
        kind: EditorKind.choice,
        initialText: item?.priority.isNotEmpty == true
            ? item!.priority
            : 'medium',
        choices: _keeping(_priorities, item?.priority ?? ''),
      ),
      EditorField(
        key: 'due_date',
        label: 'Due date',
        kind: EditorKind.date,
        initialDate: item?.due,
      ),
      EditorField(
        key: 'assigned_to',
        label: 'Assigned to',
        kind: EditorKind.person,
        companyName: _aseName,
        initialId: item?.assigneeId,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/ase-leads/tasks/' : '/ase-leads/tasks/$id/',
        body: _compact({
          'title': values['title'],
          'description': values['description'],
          'status': values['status'],
          'priority': values['priority'],
          'due_date': values['due_date'],
          'assigned_to': values['assigned_to'],
        }),
      );
    },
  );
}

Future<void> deleteAseTask(BuildContext context, AseTask item) {
  return _delete(
    context,
    title: 'Delete this task?',
    path: '/ase-leads/tasks/${item.id}/delete/',
  );
}

Future<void> editCapitalCall(BuildContext context, [CapitalCall? item]) {
  final self = _employeeId(context);
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add call' : 'Edit call',
    fields: [
      EditorField(
        key: 'name',
        label: 'Name',
        hint: 'Enter contact name',
        initialText: item?.name ?? '',
      ),
      EditorField(
        key: 'phone',
        label: 'Phone',
        hint: 'Enter phone number',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(
        key: 'email',
        label: 'Email',
        hint: 'Enter email address',
        initialText: item?.email ?? '',
      ),
      EditorField(
        key: 'company_name',
        label: 'Company Name',
        hint: 'Enter company name',
        initialText: item?.companyName ?? '',
      ),
      EditorField(
        key: 'interest',
        label: 'Interested In',
        kind: EditorKind.choice,
        initialText: item?.interest.isNotEmpty == true
            ? item!.interest
            : 'none',
        choices: _keeping(_interests, item?.interest ?? ''),
      ),
      EditorField(
        key: 'call_status',
        label: 'Call Status',
        kind: EditorKind.choice,
        initialText: item?.status.isNotEmpty == true ? item!.status : 'pending',
        choices: _keeping(_callStatuses, item?.status ?? ''),
        required: true,
      ),
      if (self == null)
        EditorField(
          key: 'assigned_to',
          label: 'Assigned To',
          kind: EditorKind.person,
          companyName: _capitalName,
          initialId: item?.assigneeId,
          placeholder: 'Unassigned',
        ),
      EditorField(
        key: 'notes',
        label: 'Notes',
        kind: EditorKind.lines,
        hint: 'Add any additional notes...',
        initialText: item?.notes ?? '',
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/capital/customers/' : '/capital/customers/$id/',
        body: _compact({
          'name': values['name'],
          'phone': values['phone'],
          'email': values['email'],
          'company_name': values['company_name'],
          'call_status': values['call_status'],
          'interest': values['interest'],
          'assigned_to': values['assigned_to'] ?? (id == null ? self : null),
          'notes': values['notes'],
        }),
      );
    },
  );
}

Future<void> deleteCapitalCall(BuildContext context, CapitalCall item) {
  return _delete(
    context,
    title: 'Delete this call?',
    path: '/capital/customers/${item.id}/',
  );
}

Future<void> editCapitalLoan(BuildContext context, [CapitalLoan? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add loan' : 'Edit loan',
    fields: [
      EditorField(
        key: 'applicant_name',
        label: 'Applicant',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'phone',
        label: 'Phone',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(key: 'email', label: 'Email', initialText: item?.email ?? ''),
      EditorField(
        key: 'address',
        label: 'Address',
        initialText: item?.address ?? '',
      ),
      EditorField(
        key: 'loan_type',
        label: 'Loan type',
        initialText: item?.type ?? '',
      ),
      EditorField(
        key: 'loan_amount',
        label: 'Amount',
        kind: EditorKind.number,
        initialText: item?.amount == null ? '' : '${item!.amount}',
      ),
      EditorField(
        key: 'tenure_months',
        label: 'Tenure in months',
        kind: EditorKind.number,
        initialText: item?.tenureMonths == null ? '' : '${item!.tenureMonths}',
      ),
      EditorField(
        key: 'interest_rate',
        label: 'Interest rate',
        kind: EditorKind.number,
        initialText: item?.interestRate == null ? '' : '${item!.interestRate}',
      ),
      EditorField(
        key: 'bank_name',
        label: 'Bank',
        initialText: item?.bank ?? '',
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        initialText: item?.status ?? '',
      ),
      EditorField(
        key: 'notes',
        label: 'Notes',
        kind: EditorKind.lines,
        initialText: item?.notes ?? '',
      ),
      EditorField(
        key: 'assigned_to',
        label: 'Assigned to',
        kind: EditorKind.person,
        companyName: _capitalName,
        initialId: item?.assigneeId,
      ),
    ],
    onSave: (values) {
      final parsed = _moneyBody(values, const [
        'loan_amount',
        'tenure_months',
        'interest_rate',
      ]);
      if (parsed is String) return Future.value(parsed);
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/capital/loans/' : '/capital/loans/$id/',
        body: _compact({
          'applicant_name': values['applicant_name'],
          'phone': values['phone'],
          'email': values['email'],
          'address': values['address'],
          'loan_type': values['loan_type'],
          ...(parsed as Map<String, dynamic>),
          'bank_name': values['bank_name'],
          'status': values['status'],
          'notes': values['notes'],
          'assigned_to': values['assigned_to'],
        }),
      );
    },
  );
}

Future<void> deleteCapitalLoan(BuildContext context, CapitalLoan item) {
  return _delete(
    context,
    title: 'Delete this loan?',
    path: '/capital/loans/${item.id}/',
  );
}

Future<void> editCapitalService(BuildContext context, [CapitalService? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add service' : 'Edit service',
    fields: [
      EditorField(
        key: 'client_name',
        label: 'Client',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'phone',
        label: 'Phone',
        initialText: item?.phone ?? '',
        required: true,
      ),
      EditorField(key: 'email', label: 'Email', initialText: item?.email ?? ''),
      EditorField(
        key: 'business_name',
        label: 'Business',
        initialText: item?.businessName ?? '',
      ),
      EditorField(
        key: 'service_type',
        label: 'Service type',
        initialText: item?.type ?? '',
      ),
      EditorField(
        key: 'financial_year',
        label: 'Financial year',
        initialText: item?.financialYear ?? '',
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        initialText: item?.status ?? '',
      ),
      EditorField(
        key: 'notes',
        label: 'Notes',
        kind: EditorKind.lines,
        initialText: item?.notes ?? '',
      ),
      EditorField(
        key: 'assigned_to',
        label: 'Assigned to',
        kind: EditorKind.person,
        companyName: _capitalName,
        initialId: item?.assigneeId,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/capital/services/' : '/capital/services/$id/',
        body: _compact({
          'client_name': values['client_name'],
          'phone': values['phone'],
          'email': values['email'],
          'business_name': values['business_name'],
          'service_type': values['service_type'],
          'financial_year': values['financial_year'],
          'status': values['status'],
          'notes': values['notes'],
          'assigned_to': values['assigned_to'],
        }),
      );
    },
  );
}

Future<void> deleteCapitalService(BuildContext context, CapitalService item) {
  return _delete(
    context,
    title: 'Delete this service?',
    path: '/capital/services/${item.id}/',
  );
}

Future<void> editCapitalTask(BuildContext context, [CapitalTask? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add task' : 'Edit task',
    fields: [
      EditorField(
        key: 'title',
        label: 'Title',
        initialText: item?.title ?? '',
        required: true,
      ),
      EditorField(
        key: 'description',
        label: 'Description',
        kind: EditorKind.lines,
        initialText: item?.description ?? '',
      ),
      EditorField(
        key: 'status',
        label: 'Status',
        initialText: item?.status ?? '',
      ),
      EditorField(
        key: 'priority',
        label: 'Priority',
        kind: EditorKind.choice,
        initialText: item?.priority.isNotEmpty == true
            ? item!.priority
            : 'medium',
        choices: _keeping(_priorities, item?.priority ?? ''),
      ),
      EditorField(
        key: 'due_date',
        label: 'Due date',
        kind: EditorKind.date,
        initialDate: item?.due,
      ),
      EditorField(
        key: 'assigned_to',
        label: 'Assigned to',
        kind: EditorKind.person,
        companyName: _capitalName,
        initialId: item?.assigneeId,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/capital/tasks/' : '/capital/tasks/$id/',
        body: _compact({
          'title': values['title'],
          'description': values['description'],
          'status': values['status'],
          'priority': values['priority'],
          'due_date': values['due_date'],
          'assigned_to': values['assigned_to'],
          if (item?.loanId != null) 'loan': item!.loanId,
          if (item?.serviceId != null) 'service': item!.serviceId,
        }),
      );
    },
  );
}

Future<void> deleteCapitalTask(BuildContext context, CapitalTask item) {
  return _delete(
    context,
    title: 'Delete this task?',
    path: '/capital/tasks/${item.id}/',
  );
}

Future<void> editCompany(BuildContext context, [AdminCompany? item]) {
  return showAdminEditor(
    context: context,
    title: item == null ? 'Add company' : 'Edit company',
    fields: [
      EditorField(
        key: 'name',
        label: 'Name',
        initialText: item?.name ?? '',
        required: true,
      ),
      EditorField(
        key: 'code',
        label: 'Code',
        initialText: item?.code ?? '',
        required: true,
      ),
      EditorField(
        key: 'is_active',
        label: 'Active',
        kind: EditorKind.toggle,
        initialBool: item?.active ?? true,
      ),
    ],
    onSave: (values) {
      final id = item?.id;
      return _write(
        context,
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/auth/companies/' : '/auth/companies/$id/',
        body: {
          'name': values['name'],
          'code': values['code'],
          'is_active': values['is_active'],
        },
      );
    },
  );
}

Future<void> deleteCompany(BuildContext context, AdminCompany item) {
  if (item.id == 1 || item.id == 2 || item.id == 3) return Future.value();
  return _delete(
    context,
    title: 'Delete ${item.name}?',
    path: '/auth/companies/${item.id}/',
  );
}

Future<void> createUser(BuildContext context, {int? companyId}) {
  return showAdminEditor(
    context: context,
    title: 'Add user',
    fields: [
      EditorField(key: 'first_name', label: 'First name', required: true),
      EditorField(key: 'last_name', label: 'Last name'),
      EditorField(key: 'email', label: 'Email', required: true),
      EditorField(key: 'phone', label: 'Phone'),
      EditorField(
        key: 'password',
        label: 'Password',
        kind: EditorKind.secret,
        required: true,
      ),
      EditorField(
        key: 'password_confirm',
        label: 'Confirm password',
        kind: EditorKind.secret,
        required: true,
      ),
      EditorField(
        key: 'role',
        label: 'Role',
        kind: EditorKind.choice,
        initialText: 'employee',
        choices: _roles,
        required: true,
      ),
      if (companyId == null)
        EditorField(
          key: 'company',
          label: 'Company',
          kind: EditorKind.company,
          required: true,
        ),
      EditorField(key: 'designation', label: 'Designation'),
      EditorField(
        key: 'joining_date',
        label: 'Joining date',
        kind: EditorKind.date,
      ),
    ],
    onSave: (values) {
      if (values['password'] != values['password_confirm']) {
        return Future.value('Passwords do not match.');
      }
      return _write(
        context,
        method: 'POST',
        path: '/auth/register/',
        body: _compact({
          'first_name': values['first_name'],
          'last_name': values['last_name'],
          'email': values['email'],
          'phone': values['phone'],
          'password': values['password'],
          'password_confirm': values['password_confirm'],
          'role': values['role'],
          'company': companyId ?? values['company'],
          'designation': values['designation'],
          'joining_date': values['joining_date'],
          'is_active': true,
          'pending_approval': false,
        }),
      );
    },
  );
}

Future<void> editUser(BuildContext context, AdminPerson person) {
  final id = person.recordId;
  if (id == null) return Future.value();
  final parts = person.name.trim().split(RegExp(r'\s+'));
  final first = parts.isEmpty ? '' : parts.first;
  final last = parts.length < 2 ? '' : parts.sublist(1).join(' ');
  return showAdminEditor(
    context: context,
    title: 'Edit ${person.name}',
    fields: [
      EditorField(
        key: 'first_name',
        label: 'First name',
        initialText: first,
        required: true,
      ),
      EditorField(key: 'last_name', label: 'Last name', initialText: last),
      EditorField(key: 'email', label: 'Email', initialText: person.email),
      EditorField(key: 'phone', label: 'Phone', initialText: person.phone),
      EditorField(
        key: 'designation',
        label: 'Designation',
        initialText: person.designation,
      ),
      EditorField(
        key: 'role',
        label: 'Role',
        kind: EditorKind.choice,
        initialText: person.role.toLowerCase(),
        choices: _keeping(_roles, person.role.toLowerCase()),
        required: true,
      ),
    ],
    onSave: (values) {
      return _write(
        context,
        method: 'PUT',
        path: '/auth/users/$id/update/',
        body: _compact({
          'first_name': values['first_name'],
          'last_name': values['last_name'],
          'email': values['email'],
          'phone': values['phone'],
          'designation': values['designation'],
          'role': values['role'],
        }),
      );
    },
  );
}

Future<void> toggleUser(BuildContext context, AdminPerson person) {
  final id = person.recordId;
  if (id == null) return Future.value();
  return _act(context, method: 'POST', path: '/auth/users/$id/toggle-active/');
}

Future<void> deleteUser(BuildContext context, AdminPerson person) {
  final id = person.recordId;
  if (id == null) return Future.value();
  return _delete(
    context,
    title: 'Delete ${person.name}?',
    path: '/auth/users/$id/delete/',
  );
}

Future<void> approveUser(BuildContext context, AdminPerson person) {
  final id = person.recordId;
  if (id == null) return Future.value();
  return _act(context, method: 'POST', path: '/auth/users/$id/approve/');
}

Future<void> rejectUser(BuildContext context, AdminPerson person) {
  final id = person.recordId;
  if (id == null) return Future.value();
  return _act(context, method: 'POST', path: '/auth/users/$id/reject/');
}

Future<void> editBranding(BuildContext context, AppBranding branding) {
  return showAdminEditor(
    context: context,
    title: 'Edit branding',
    fields: [
      EditorField(
        key: 'app_name',
        label: 'App name',
        initialText: branding.name,
        required: true,
      ),
      EditorField(
        key: 'primary_color',
        label: 'Primary color',
        initialText: branding.primary,
      ),
      EditorField(
        key: 'accent_color',
        label: 'Accent color',
        initialText: branding.accent,
      ),
      EditorField(
        key: 'sidebar_color',
        label: 'Sidebar color',
        initialText: branding.sidebar,
      ),
      EditorField(
        key: 'custom_css',
        label: 'Custom CSS',
        kind: EditorKind.lines,
        initialText: branding.customCss,
      ),
    ],
    onSave: (values) {
      return _write(
        context,
        method: 'PUT',
        path: '/app-settings/update/',
        body: _compact({
          'app_name': values['app_name'],
          'primary_color': values['primary_color'],
          'accent_color': values['accent_color'],
          'sidebar_color': values['sidebar_color'],
          'custom_css': values['custom_css'],
        }),
      );
    },
  );
}

Future<void> resetBranding(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Reset branding?'),
      content: const Text('This restores the saved branding on the live site.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Reset'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await _act(context, method: 'POST', path: '/app-settings/reset/');
}

List<EditorChoice> _keeping(List<EditorChoice> choices, String current) {
  if (current.isEmpty || choices.any((choice) => choice.value == current)) {
    return choices;
  }
  return [EditorChoice(current, current), ...choices];
}

String _projectChoice(GroupProject project) {
  if (project.location.isEmpty || project.location == project.name) {
    return project.name;
  }
  return '${project.name}\n${project.location}';
}

String _money(int? amount) {
  if (amount == null || amount <= 0) return '';
  return '$amount';
}

Object _moneyBody(Map<String, Object?> values, List<String> keys) {
  final parsed = <String, dynamic>{};
  for (final key in keys) {
    final raw = (values[key] as String? ?? '').trim();
    if (raw.isEmpty) continue;
    final number = num.tryParse(raw);
    if (number == null) return '$raw is not a number.';
    parsed[key] = number;
  }
  return parsed;
}

Future<void> importGroupCalls(BuildContext context) {
  final self = _employeeId(context);
  return showBulkImport(
    context,
    groupCallImport,
    formFields: {'company': '1', if (self != null) 'assigned_to': '$self'},
  );
}

Future<void> importAseLeads(BuildContext context) {
  final self = _employeeId(context);
  return showBulkImport(
    context,
    aseLeadImport,
    rowDefaults: {'company': 2, 'assigned_to': ?self},
    rowPath: _aseRowPath(context, '/ase-leads/'),
  );
}

Future<void> importAseCalls(BuildContext context) {
  final self = _employeeId(context);
  return showBulkImport(
    context,
    aseCallImport,
    rowDefaults: {'company': 2, 'assigned_to': ?self},
    rowPath: _aseRowPath(context, '/ase/customers/'),
  );
}

/// The ASE bulk endpoints file an admin's rows under the admin's own company,
/// so admins create each row through the normal create endpoint instead.
String? _aseRowPath(BuildContext context, String path) =>
    AppScope.of(context).isAdmin ? path : null;

/// Admins and managers leave assignment to the server's round-robin.
Future<void> importGroupLeads(BuildContext context) {
  final self = _employeeId(context);
  return showBulkImport(
    context,
    groupLeadImport,
    rowDefaults: {'company': 1, 'assigned_to': ?self},
  );
}

/// Project ID also accepts the project's name.
Future<void> importGroupTasks(BuildContext context) {
  final scope = AppScope.of(context);
  final projects =
      scope.adminSnapshot?.projectRecords ??
      scope.staffSnapshot?.projectRecords ??
      const <GroupProject>[];
  return showBulkImport(
    context,
    groupTaskImport,
    rowDefaults: const {'company': 1},
    linkRows: scope.linkGroupLeads,
    lookups: {
      'project_id': {
        for (final project in projects)
          if (project.name.trim().isNotEmpty)
            importKey(project.name): project.id,
      },
    },
  );
}

Future<void> importCapitalCalls(BuildContext context) {
  final self = _employeeId(context);
  return showBulkImport(
    context,
    capitalCallImport,
    rowDefaults: {'assigned_to': ?self},
  );
}

Future<void> importCapitalLoans(BuildContext context) {
  return showBulkImport(context, capitalLoanImport);
}

Future<void> importCapitalServices(BuildContext context) {
  return showBulkImport(context, capitalServiceImport);
}

Future<void> importCapitalTasks(BuildContext context) {
  return showBulkImport(context, capitalTaskImport);
}

int? _employeeId(BuildContext context) {
  final model = AppScope.of(context);
  if (model.isAdmin) return null;
  final data = model.staffSnapshot;
  if (data == null || data.isManager) return null;
  return data.accountUserId;
}

Map<String, dynamic> _compact(Map<String, dynamic> body) {
  final copy = Map<String, dynamic>.of(body);
  copy.removeWhere((key, value) {
    if (value == null) return true;
    if (value is String && value.trim().isEmpty) return true;
    return false;
  });
  return copy;
}

Future<String?> _write(
  BuildContext context, {
  required String method,
  required String path,
  Map<String, dynamic>? body,
}) {
  return runWithAdminBusy(
    context,
    () =>
        AppScope.of(context).writeAdmin(method: method, path: path, body: body),
  );
}

Future<void> _act(
  BuildContext context, {
  required String method,
  required String path,
  Map<String, dynamic>? body,
}) async {
  final error = await _write(context, method: method, path: path, body: body);
  if (error != null && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }
}

Future<void> _delete(
  BuildContext context, {
  required String title,
  required String path,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: const Text('This removes the record from the live site.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Delete', style: TextStyle(color: context.colors.danger)),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await _act(context, method: 'DELETE', path: path);
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Convert'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

Future<String?> _ask(
  BuildContext context, {
  required String title,
  required String label,
}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text('Reject'),
        ),
      ],
    ),
  ).whenComplete(controller.dispose);
}
