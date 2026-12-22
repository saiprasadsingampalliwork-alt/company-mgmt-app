import 'package:flutter/material.dart';

import 'admin_nav.dart';
import 'admin_snapshot.dart';

/// Screens a staff or manager account opens after sign-in.
class StaffNav {
  const StaffNav._();

  static const myWork = AdminDestination(
    id: 'my-work',
    label: 'Dashboard',
    title: 'Dashboard',
    icon: Icons.grid_view_rounded,
  );

  static const leaves = AdminDestination(
    id: 'common-leaves',
    label: 'Leaves',
    title: 'Leaves',
    icon: Icons.event_note_outlined,
  );

  static const holidays = AdminDestination(
    id: 'common-holidays',
    label: 'Holidays',
    title: 'Holiday Calendar',
    icon: Icons.calendar_today_outlined,
  );

  static const settings = AdminDestination(
    id: 'settings',
    label: 'Settings',
    title: 'Settings',
    icon: Icons.settings_outlined,
  );

  static List<AdminDestination> menu(AdminSnapshot data) {
    final groupId = switch (data.companyName) {
      'ASE Technologies' => 'ase',
      'Eswari Group' => 'group',
      'Eswari Capital' => 'capital',
      _ => null,
    };
    final company = [
      for (final group in AdminNav.groups)
        if (group.id == groupId) group,
    ];
    final items = company.isEmpty
        ? const <AdminDestination>[]
        : company.first.items;
    final home = data.isManager
        ? const AdminDestination(
            id: 'my-work',
            label: 'Dashboard',
            title: 'Dashboard',
            icon: Icons.grid_view_rounded,
          )
        : myWork;
    return [
      home,
      for (final item in items)
        if (data.isManager ||
            (!item.id.endsWith('-employees') &&
                !item.id.endsWith('-dashboard')))
          item,
      holidays,
      leaves,
      if (!data.isManager) settings,
    ];
  }

  /// Home row plus the three lists this person opens most often.
  static List<AdminDestination> shortcuts(List<AdminDestination> menu) {
    const preferred = {
      'my-work',
      'ase-calls',
      'group-calls',
      'capital-calls',
      'ase-leads',
      'group-leads',
      'capital-loans',
      'ase-tasks',
      'group-tasks',
      'capital-tasks',
    };
    final picked = [
      for (final item in menu)
        if (preferred.contains(item.id)) item,
    ];
    if (picked.length <= 4) return picked;
    return picked.take(4).toList();
  }
}

/// Decides which records belong to the signed-in person.
class StaffBooks {
  const StaffBooks(this.data);

  final AdminSnapshot data;

  bool get manager => data.isManager;

  String get fullName =>
      '${data.firstName} ${data.lastName}'.trim().toLowerCase();

  bool owns(int? id, String name) {
    final me = data.accountUserId;
    if (me != null && id != null && id == me) return true;
    final who = name.trim().toLowerCase();
    return fullName.isNotEmpty && who.isNotEmpty && who == fullName;
  }

  List<T> companyOrMine<T>(List<T> items, bool Function(T item) mine) {
    if (manager) return items;
    return [
      for (final item in items)
        if (mine(item)) item,
    ];
  }

  List<AseCall> get aseCalls => companyOrMine(
    data.aseCallRecords,
    (call) => owns(call.assigneeId, call.assignee),
  );

  List<AseLead> get aseLeads => companyOrMine(
    data.aseLeadRecords,
    (lead) =>
        owns(lead.createdById, lead.createdBy) || owns(null, lead.assignee),
  );

  List<AseTask> get aseTasks => companyOrMine(
    data.aseTaskRecords,
    (task) =>
        owns(task.assigneeId, task.assignee) || owns(null, task.createdBy),
  );

  List<GroupCall> get groupCalls => companyOrMine(
    data.groupCallRecords,
    (call) => owns(call.assigneeId, call.assignee),
  );

  List<GroupLead> get groupLeads => companyOrMine(
    data.groupLeadRecords,
    (lead) =>
        owns(lead.assigneeId, lead.assignee) ||
        owns(lead.createdById, lead.createdBy),
  );

  List<GroupTask> get groupTasks => companyOrMine(
    data.groupTaskRecords,
    (task) => owns(task.assigneeId, task.assignee),
  );

  List<CapitalCall> get capitalCalls => companyOrMine(
    data.capitalCallRecords,
    (call) => owns(call.assigneeId, call.assignee),
  );

  List<CapitalLoan> get loans => companyOrMine(
    data.loanRecords,
    (loan) =>
        owns(loan.assigneeId, loan.assignee) || owns(null, loan.createdBy),
  );

  List<CapitalService> get services => companyOrMine(
    data.serviceRecords,
    (service) =>
        owns(service.assigneeId, service.assignee) ||
        owns(null, service.createdBy),
  );

  List<CapitalTask> get capitalTasks => companyOrMine(
    data.capitalTaskRecords,
    (task) => owns(task.assigneeId, task.assignee),
  );

  List<AseActivity> get activity {
    final source = data.companyName == 'Eswari Capital'
        ? data.capitalActivityRecords
        : data.companyName == 'Eswari Group'
        ? (data.groupActivityRecords.isNotEmpty
              ? data.groupActivityRecords
              : data.activityRecords)
        : data.activityRecords;
    return companyOrMine(source, (entry) => owns(entry.userId, entry.userName));
  }

  List<AdminLeave> get leaves => companyOrMine(
    data.leaveRequests,
    (leave) => owns(leave.userId, leave.name),
  );

  /// Requests this person filed. A manager does not review other people's leave.
  List<AdminLeave> get myLeaves => data.leaveRequests
      .where((leave) => owns(leave.userId, leave.name))
      .toList();

  List<AseCall> get myAseCalls => data.aseCallRecords
      .where((call) => owns(call.assigneeId, call.assignee))
      .toList();

  List<AseLead> get myAseLeads => data.aseLeadRecords
      .where(
        (lead) =>
            owns(lead.createdById, lead.createdBy) || owns(null, lead.assignee),
      )
      .toList();

  List<AseTask> get myAseTasks => data.aseTaskRecords
      .where(
        (task) =>
            owns(task.assigneeId, task.assignee) || owns(null, task.createdBy),
      )
      .toList();

  List<GroupCall> get myGroupCalls => data.groupCallRecords
      .where((call) => owns(call.assigneeId, call.assignee))
      .toList();

  List<GroupLead> get myGroupLeads => data.groupLeadRecords
      .where(
        (lead) =>
            owns(lead.assigneeId, lead.assignee) ||
            owns(lead.createdById, lead.createdBy),
      )
      .toList();

  List<GroupTask> get myGroupTasks => data.groupTaskRecords
      .where((task) => owns(task.assigneeId, task.assignee))
      .toList();

  List<CapitalCall> get myCapitalCalls => data.capitalCallRecords
      .where((call) => owns(call.assigneeId, call.assignee))
      .toList();

  List<CapitalLoan> get myLoans => data.loanRecords
      .where(
        (loan) =>
            owns(loan.assigneeId, loan.assignee) || owns(null, loan.createdBy),
      )
      .toList();

  List<CapitalService> get myServices => data.serviceRecords
      .where(
        (service) =>
            owns(service.assigneeId, service.assignee) ||
            owns(null, service.createdBy),
      )
      .toList();

  List<CapitalTask> get myCapitalTasks => data.capitalTaskRecords
      .where((task) => owns(task.assigneeId, task.assignee))
      .toList();

  List<AseActivity> get myActivity {
    final source = data.companyName == 'Eswari Capital'
        ? data.capitalActivityRecords
        : data.companyName == 'Eswari Group'
        ? (data.groupActivityRecords.isNotEmpty
              ? data.groupActivityRecords
              : data.activityRecords)
        : data.activityRecords;
    return source.where((entry) => owns(entry.userId, entry.userName)).toList();
  }
}
