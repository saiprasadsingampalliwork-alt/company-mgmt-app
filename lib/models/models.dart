import 'package:flutter/material.dart';

enum AppSection {
  dashboard('CONNECTS Dashboard', Icons.dashboard_outlined, 'Dashboard'),
  announcements('Announcements', Icons.campaign_outlined, 'Announcements'),
  holidays('Holiday Calendar', Icons.event_outlined, 'Holidays'),
  leaves('My Leaves', Icons.event_busy_outlined, 'Leaves'),
  calls('ASE Calls', Icons.phone_outlined, 'Calls'),
  leads('ASE Leads', Icons.person_outline, 'Leads'),
  tasks('ASE Tasks', Icons.checklist_outlined, 'Tasks'),
  projects('Projects', Icons.apartment_outlined, 'Projects'),
  analytics(
    'Conversion Analytics',
    Icons.insights_outlined,
    'Conversion Analytics',
  ),
  activity('Activity Logs', Icons.receipt_long_outlined, 'Activity Logs'),
  reports('Reports', Icons.assessment_outlined, 'Reports'),
  settings('Settings', Icons.settings_outlined, 'Settings');

  const AppSection(this.title, this.icon, this.menuLabel);

  final String title;
  final IconData icon;
  final String menuLabel;
}

const kServiceInterests = [
  'SEO',
  'Social Media Marketing',
  'Content Marketing',
  'Pay-Per-Click',
  'Email Marketing',
  'Web Design & Development',
];

const kLeaveTypes = [
  'Casual Leave',
  'Sick Leave',
  'Earned Leave',
  'Unpaid Leave',
];

const kCallStatuses = ['Pending', 'Answered', 'Not answered'];

const kLeadStages = ['New', 'Demo done', 'Presentation', 'Quote'];

const kStageShort = ['New', 'Demo', 'Present.', 'Quote'];

const kPriorities = ['Low', 'Medium', 'High'];

const kTaskStatuses = ['Pending', 'In progress', 'Completed'];

const kTaskTypes = ['Call', 'Email', 'Proposal', 'Meeting', 'Follow-up'];

const kAssignees = [
  'Shivani Sangaru',
  'SAILAJA',
  'Bhamidipati Venkata Krishna Avinash',
  'Bondada Sravani',
  'JAHNAVI',
  'Sai Prasad Singampalli',
];

const kQuickRanges = [
  'This Month',
  'Last Month',
  'Last 3 Months',
  'This Week',
  'Today',
  'All Time',
];

const kAutoRefreshOptions = [0, 15, 30, 60];

const kProjectTypes = ['Apartment', 'Villa', 'Independent House', 'Plot'];

const kProjectStatuses = ['Ready To Go', 'Ongoing', 'Upcoming', 'Pre-Launch'];

const kActivityCategories = ['Call', 'Lead', 'Project', 'Sign in'];

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.priority,
    required this.author,
    required this.body,
    required this.active,
    required this.expiry,
  });

  final String id;
  final String title;
  final String priority;
  final String author;
  final String body;
  final bool active;
  final String expiry;
}

class Holiday {
  const Holiday({required this.date, required this.name, required this.type});

  final DateTime date;
  final String name;
  final String type;
}

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.employeeName,
    required this.type,
    required this.start,
    required this.end,
    required this.reason,
    required this.status,
    this.documentName,
  });

  final String id;
  final String employeeName;
  final String type;
  final DateTime start;
  final DateTime end;
  final String reason;
  final String status;
  final String? documentName;
}

class CallRecord {
  const CallRecord({
    required this.id,
    required this.name,
    required this.company,
    required this.phone,
    required this.email,
    required this.status,
    required this.services,
    required this.createdAt,
    this.followUp,
    this.notes = '',
  });

  final String id;
  final String name;
  final String company;
  final String phone;
  final String email;
  final String status;
  final List<String> services;
  final DateTime createdAt;
  final DateTime? followUp;
  final String notes;
}

class Lead {
  const Lead({
    required this.id,
    required this.company,
    required this.contact,
    required this.phone,
    required this.email,
    required this.stage,
    required this.services,
    required this.budget,
    required this.priority,
    required this.projectValue,
    this.nextFollowUp,
  });

  final String id;
  final String company;
  final String contact;
  final String phone;
  final String email;
  final String stage;
  final List<String> services;
  final String budget;
  final String priority;
  final String projectValue;
  final DateTime? nextFollowUp;
}

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.status,
    required this.towerDetails,
    required this.minPrice,
    required this.maxPrice,
    required this.launchDate,
    required this.description,
    required this.flatAvailability,
    this.possessionDate,
    this.amenities = const [],
    this.landmarks = const [],
    this.coverUrl,
    this.blueprintUrl,
    this.galleryCount = 1,
  });

  final String id;
  final String name;
  final String location;
  final String type;
  final String status;
  final String towerDetails;
  final int minPrice;
  final int maxPrice;
  final DateTime launchDate;
  final DateTime? possessionDate;
  final String description;
  final String flatAvailability;
  final List<String> amenities;
  final List<String> landmarks;
  final String? coverUrl;
  final String? blueprintUrl;
  final int galleryCount;
}

class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.actor,
    required this.action,
    required this.target,
    required this.category,
    required this.at,
  });

  final String id;
  final String actor;
  final String action;
  final String target;
  final String category;
  final DateTime at;
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.status,
    required this.company,
    required this.due,
    required this.priority,
    required this.type,
    required this.assignee,
  });

  final String id;
  final String title;
  final String status;
  final String company;
  final DateTime due;
  final String priority;
  final String type;
  final String assignee;
}
