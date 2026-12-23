import 'package:eswari_connects/app.dart';
import 'package:eswari_connects/models/admin_snapshot.dart';
import 'package:eswari_connects/screens/admin_ase_calls.dart';
import 'package:eswari_connects/screens/admin_group_analytics.dart';
import 'package:eswari_connects/screens/admin_branding.dart';
import 'package:eswari_connects/screens/admin_capital_tools.dart';
import 'package:eswari_connects/screens/admin_companies.dart';
import 'package:eswari_connects/screens/admin_pending_users.dart';
import 'package:eswari_connects/screens/admin_unified_analytics.dart';
import 'package:eswari_connects/state/app_model.dart';
import 'package:eswari_connects/theme/connects_theme.dart';
import 'package:eswari_connects/utils/format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the admin feeds into counts and cards', () {
    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'first_name': 'Eswari',
          'last_name': 'connects',
          'email': 'admin@example.com',
        },
      },
      feeds: {
        'companies': [
          {
            'id': 2,
            'name': 'ASE Technologies',
            'code': 'ASE',
            'logo_url': 'http://eswariconnects.com/media/logo.png',
            'is_active': true,
          },
        ],
        'users': [
          {
            'first_name': 'DASARI',
            'last_name': 'AKANKSHA VINCY',
            'role': 'employee',
            'designation': 'BDA',
            'company': 2,
            'company_info': {'id': 2, 'name': 'ASE Technologies'},
            'phone': '9000000000',
          },
        ],
        'pending': {'count': 0, 'users': []},
        'aseStats': {
          'total': 2151,
          'converted': 25,
          'pending_calls': 787,
          'by_call_status': {
            'pending': {'count': 787, 'label': 'Pending'},
            'answered': {'count': 273, 'label': 'Answered'},
          },
        },
        'aseLeadStats': {
          'total': 1386,
          'total_estimated_value': 250000,
          'by_status': {
            'new': {'count': 1331, 'label': 'New Lead'},
          },
        },
        'aseOverdue': {'count': 0},
        'groupLeads': {
          'count': 445,
          'results': [
            {
              'name': 'Dharma rao',
              'requirement_type': 'apartment',
              'bhk_requirement': 2,
              'status': 'new',
              'company': 1,
            },
          ],
        },
        'hotLeads': {'count': 50, 'results': []},
        'capitalCalls': {'count': 3199, 'results': []},
        'loans': {'count': 30, 'results': []},
        'leaves': {
          'count': 1,
          'results': [
            {
              'user_name': 'DASARI AKANKSHA VINCY',
              'leave_type': 'other',
              'start_date': '2026-11-12',
              'end_date': '2026-11-13',
              'duration_days': 2,
              'status': 'pending',
              'reason': 'Personal',
              'company': 2,
            },
          ],
        },
        'notifications': [
          {
            'title': 'New Leave Request',
            'message': 'other leave',
            'is_read': false,
            'created_at': '2026-11-12T12:50:42.849918+05:30',
          },
        ],
      },
    );

    expect(snapshot.firstName, 'Eswari');
    expect(snapshot.companies.single.logoUrl, startsWith('https://'));
    expect(snapshot.peopleIn('ASE Technologies'), hasLength(1));
    expect(snapshot.aseCallCount, 2151);
    expect(snapshot.asePendingCalls, 787);
    expect(snapshot.aseLeadCount, 1386);
    expect(snapshot.aseCallStatuses.first.label, 'Pending');
    expect(snapshot.groupLeadCount, 445);
    expect(snapshot.hotLeadCount, 50);
    expect(snapshot.groupLeads.single.title, 'Dharma rao');
    expect(snapshot.groupLeads.single.subtitle, contains('2 BHK'));
    expect(snapshot.capitalCallCount, 3199);
    expect(snapshot.loanCount, 30);
    expect(snapshot.pendingLeaves, 1);
    expect(snapshot.leaveRequests.single.type, 'Other');
    expect(snapshot.leaveRequests.single.status, 'Pending');
    expect(snapshot.leaveRequests.single.start, DateTime(2026, 11, 12));
    expect(snapshot.unreadNotifications, 1);
    expect(snapshot.pendingUsers, isEmpty);
  });

  testWidgets('live admin home shows the loaded counts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'first_name': 'Eswari',
          'last_name': 'connects',
          'email': 'admin@example.com',
        },
      },
      feeds: {
        'aseStats': {
          'total': 2151,
          'converted': 25,
          'pending_calls': 787,
          'by_call_status': {
            'pending': {'count': 787, 'label': 'Pending'},
          },
        },
        'aseLeadStats': {
          'total': 1386,
          'by_status': {
            'new': {'count': 1331, 'label': 'New Lead'},
            'demo_done': {'count': 12, 'label': 'Demo Done'},
            'presentation': {'count': 1, 'label': 'Presentation'},
            'quotation': {'count': 12, 'label': 'Quotation'},
            'custom': {'count': 2, 'label': 'Custom'},
          },
        },
        'groupCalls': {'count': 4492, 'results': []},
        'groupLeads': {
          'count': 445,
          'results': [
            {
              'name': 'Lakshmi Remind',
              'status': 'reminder',
              'phone': '9000012345',
              'follow_up_date': '2020-01-15T09:30:00+05:30',
            },
          ],
        },
        'hotLeads': {'count': 50, 'results': []},
        'projects': {'count': 17, 'results': []},
        'capitalCalls': {'count': 3199, 'results': []},
        'loans': {'count': 30, 'results': []},
        'services': {'count': 7, 'results': []},
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    expect(find.text('2,151'), findsOneWidget);
    expect(find.text('1,386'), findsOneWidget);
    expect(find.text('445'), findsOneWidget);
    expect(find.text('50 hot leads'), findsOneWidget);
    expect(find.text('Eswari Group Leads'), findsOneWidget);
    expect(find.text('4,492'), findsNothing);
    expect(find.text('Team Overview'), findsNothing);
    expect(find.text('Unified Analytics'), findsNothing);

    await _reveal(tester, 'Eswari Group — Leads by Status');
    await _reveal(tester, 'Tasks by Status');
    await _reveal(tester, 'ASE Technologies — Leads by Status');
    expect(find.text('1,386'), findsWidgets);
    expect(find.text('1,358'), findsNothing);
    expect(find.text('Other'), findsOneWidget);
    await _reveal(tester, 'Eswari Capital — Overview');
    expect(find.text('3,199'), findsNothing);
    await _reveal(tester, 'Reminders');
    expect(find.text('Your lead follow-up reminders'), findsOneWidget);
    expect(find.text('Overdue (1)'), findsOneWidget);
    expect(find.text('Lakshmi Remind'), findsOneWidget);
    expect(find.text('9:30 AM'), findsOneWidget);
    await _reveal(tester, 'No birthdays today');
    expect(find.text('Birthdays'), findsOneWidget);
    expect(find.text('No birthdays today'), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('COMMON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Birthday Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('No birthdays added yet'), findsOneWidget);
    expect(find.text("Today's Birthdays"), findsOneWidget);
    expect(find.text('Total Birthdays'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
  });

  testWidgets('announcements open into the full message', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: const {
        'announcements': {
          'results': [
            {
              'title': 'Working Day Announcement on 21-08-2026',
              'message': 'Dear Team,\n\nFriday is a working day.',
              'priority': 'high',
              'is_active': true,
              'created_by_name': 'Eswari connects',
              'created_at': '2026-08-20T10:00:00+05:30',
              'companies_detail': [
                {'name': 'ASE Technologies'},
                {'name': 'Eswari Capital'},
                {'name': 'Eswari Group'},
              ],
              'target_roles': ['employee', 'manager'],
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('COMMON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();

    expect(find.text('Announcement Management'), findsOneWidget);
    expect(find.text('Search announcement'), findsOneWidget);
    expect(
      filterBar('All Priorities · All Roles · All Status'),
      findsOneWidget,
    );
    expect(find.text('By Eswari connects'), findsOneWidget);
    expect(find.text('No expiry'), findsOneWidget);
    expect(find.byTooltip('Create announcement'), findsOneWidget);

    await tester.tap(find.byTooltip('Create announcement'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Message'), findsWidgets);
    await tester.drag(find.text('Title'), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('announcement-save')));
    await tester.pumpAndSettle();
    expect(find.text('Title and message are required.'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Working Day Announcement on 21-08-2026'));
    await tester.pumpAndSettle();
    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Full announcement details'), findsNothing);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));

    await tester.drag(find.text('Message'), const Offset(0, -400));
    await tester.pumpAndSettle();
    final expanded = tester
        .getSize(find.byType(DraggableScrollableSheet))
        .height;
    expect(expanded, closeTo(844 * 0.9, 24));
    expect(find.textContaining('Friday is a working day.'), findsWidgets);
    expect(find.text('ASE Technologies'), findsOneWidget);
    expect(find.text('Eswari Capital'), findsOneWidget);
    expect(find.text('Eswari Group'), findsOneWidget);
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Aug 20, 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Message'), findsNothing);

    await tester.tap(filterBar('All Priorities · All Roles · All Status'));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    await tester.tap(find.text('Low'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(
      find.text('No announcements found matching your filters'),
      findsOneWidget,
    );
  });

  testWidgets('birthday calendar shows the next birthday', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: const {
        'birthdays': {
          'results': [
            {
              'employee_name': 'dileep',
              'employee_role': 'employee',
              'employee_company': 'ASE Technologies',
              'employee_email': 'dileep@ase.example',
              'birth_date': '2004-05-25',
              'age': 22,
              'show_age': true,
              'next_birthday': '2027-05-25',
              'days_until_birthday': 193,
              'is_birthday_today': false,
              'announce_birthday': true,
            },
            {
              'employee_name': 'JAHNAVI',
              'employee_role': 'employee',
              'employee_company': 'Eswari Group',
              'birth_date': '2001-08-03',
              'age': 25,
              'show_age': false,
              'next_birthday': '2027-08-03',
              'days_until_birthday': 5,
              'announce_birthday': false,
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('COMMON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Birthday Calendar'));
    await tester.pumpAndSettle();

    expect(find.text("Today's Birthdays"), findsOneWidget);
    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('This Month'), findsOneWidget);
    expect(find.text('Total Birthdays'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2 of 2 birthdays'), findsOneWidget);
    expect(find.text('employee • ASE Technologies'), findsOneWidget);
    expect(find.text('May 25, 2004'), findsOneWidget);
    expect(find.text('22 years'), findsOneWidget);
    expect(find.text('MAY'), findsWidgets);
    expect(find.text('193 days'), findsOneWidget);
    expect(find.text('Announce: Yes'), findsOneWidget);
    expect(find.text('Hidden'), findsOneWidget);
    expect(find.text('5 days'), findsOneWidget);
    expect(find.text('Add'), findsNothing);

    await tester.enterText(find.byType(TextField), 'dileep@ase');
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 birthdays'), findsOneWidget);
    expect(find.text('JAHNAVI'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(filterBar('All Roles · All Companies'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eswari Group').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('dileep'), findsNothing);
    expect(find.text('JAHNAVI'), findsOneWidget);
  });

  testWidgets('holiday calendar lists the selected year', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    String iso(DateTime date) {
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '${date.year}-$month-$day';
    }

    final next = DateTime(today.year, today.month, today.day + 1);
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'holidays': {
          'results': [
            {
              'name': 'Foundation Day',
              'start_date': iso(today),
              'end_date': iso(next),
              'holiday_type': 'company',
              'description': 'Office closed',
              'is_recurring': true,
            },
            {
              'name': 'Republic Day',
              'start_date': '${today.year}-01-26',
              'holiday_type': 'national',
              'description': 'National holiday',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('COMMON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Holidays'));
    await tester.pumpAndSettle();

    expect(find.text('Holiday Calendar'), findsOneWidget);
    expect(find.text('Holiday Management'), findsNothing);
    expect(find.text('Create and manage company holidays'), findsNothing);
    expect(find.text('Calendar View'), findsNothing);
    expect(find.text('Holiday Types'), findsOneWidget);
    expect(find.text('List View'), findsOneWidget);
    expect(find.text('National'), findsWidgets);
    expect(find.text('Religious'), findsOneWidget);
    expect(find.text('Optional'), findsOneWidget);
    expect(find.text('Foundation Day'), findsWidgets);
    expect(find.text('Add Holiday'), findsNothing);
    await _reveal(tester, '2 days');
    expect(find.text('Office closed'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'republic');
    await tester.pumpAndSettle();
    await _reveal(tester, 'Republic Day');
    expect(find.text('Office closed'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    for (var step = 0; step < 6; step++) {
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
    }
    await _reveal(tester, 'No holidays found matching your search');
  });

  testWidgets('leave management lists the visible month', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    String iso(DateTime date) {
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '${date.year}-$month-$day';
    }

    final other = DateTime(today.year, today.month + 1, 4);
    final otherEnd = DateTime(other.year, other.month, 5);
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'leaves': {
          'results': [
            {
              'user_name': 'Lakshmi Ummidi',
              'user_role': 'employee',
              'leave_type': 'casual',
              'start_date': iso(today),
              'end_date': iso(today),
              'reason': 'Festival at home',
              'status': 'pending',
              'document_url': 'https://eswariconnects.com/media/leave.pdf',
            },
            {
              'user_name': 'Nandini Gottipati',
              'user_role': 'manager',
              'leave_type': 'sick',
              'start_date': iso(other),
              'end_date': iso(otherEnd),
              'reason': 'Fever',
              'status': 'approved',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('COMMON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leaves'));
    await tester.pumpAndSettle();

    expect(find.text('Leave Management'), findsOneWidget);
    expect(find.text('TOTAL'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('PENDING'), findsOneWidget);
    expect(find.text('APPROVED'), findsOneWidget);
    expect(find.text('REJECTED'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1 leave request'), findsNothing);
    expect(
      find.text('${monthNames[today.month - 1]} ${today.year}'),
      findsNothing,
    );
    expect(find.text('Lakshmi Ummidi'), findsOneWidget);
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('Casual Leave'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('1 day(s)'), findsOneWidget);
    expect(find.text('Festival at home'), findsOneWidget);
    expect(find.text('Doc'), findsOneWidget);
    expect(find.text('Nandini Gottipati'), findsNothing);

    await tester.tap(find.text('Lakshmi Ummidi'));
    await tester.pumpAndSettle();
    expect(find.text('Reason'), findsOneWidget);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.drag(find.text('Reason'), const Offset(0, -400));
    await tester.pumpAndSettle();
    final expanded = tester
        .getSize(find.byType(DraggableScrollableSheet))
        .height;
    expect(expanded, closeTo(844 * 0.9, 24));
    expect(find.text('Festival at home'), findsWidgets);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Reason'), findsNothing);
    expect(find.text('Approve'), findsNothing);
    expect(find.text('Reject'), findsNothing);

    final filters =
        'All Employees · All Status · ${monthShort[today.month - 1]} ${today.year}';
    await tester.tap(filterBar(filters));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Date range'), findsOneWidget);
    expect(find.text('Month'), findsNothing);
    expect(find.text('Filter by date'), findsNothing);
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('Lakshmi Ummidi'), findsOneWidget);

    await tester.tap(filterBar(filters));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approved'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('Lakshmi Ummidi'), findsNothing);
    expect(find.text('No leave requests for'), findsNothing);
    expect(find.textContaining('No leave requests for'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('ase dashboard matches the website figures', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tasks = [
      for (var index = 0; index < 8; index++) {'status': 'pending'},
      for (var index = 0; index < 6; index++) {'status': 'in_progress'},
      for (var index = 0; index < 6; index++) {'status': 'completed'},
    ];
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'aseStats': {
          'total': 2151,
          'converted': 25,
          'pending': 787,
          'by_call_status': {
            'answered': {'count': 2, 'label': 'Answered'},
            'pending': {'count': 787, 'label': 'Pending'},
            'not_answered': {'count': 9, 'label': 'Not Answered'},
            'busy': {'count': 0, 'label': 'Busy'},
            'not_interested': {'count': 1, 'label': 'Not Interested'},
          },
        },
        'aseLeadStats': {
          'total': 1386,
          'by_status': {
            'new': {'count': 1331, 'label': 'New Lead'},
            'demo_done': {'count': 4, 'label': 'Demo Done'},
            'presentation': {'count': 4, 'label': 'Presentation'},
            'callback': {'count': 11, 'label': 'Callback'},
          },
        },
        'aseOverdue': {'count': 0},
        'aseFollowUps': {'count': 0},
        'aseTasks': {'count': 20, 'results': tasks},
        'aseTeam': {
          'employees': [
            {
              'name': 'vinay',
              'calls_today': 12,
              'answered_today': 0,
              'answered_rate': 0,
              'conversions_this_week': 1,
            },
          ],
        },
        'groupLeads': {
          'results': [
            {
              'name': 'Varma garu',
              'status': 'reminder',
              'follow_up_date': '2026-11-01T10:00:00+05:30',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();

    expect(find.text('ASE Technologies Dashboard'), findsOneWidget);
    expect(find.text('Call Activity'), findsOneWidget);
    expect(find.text('2,151'), findsWidgets);
    expect(find.text('0% answer rate'), findsOneWidget);
    expect(find.text('787'), findsWidgets);
    expect(find.text('Requires action'), findsOneWidget);
    expect(find.text('9 unanswered + 0 busy'), findsOneWidget);
    expect(find.text('Lead Pipeline'), findsOneWidget);
    expect(find.text('1,386'), findsWidgets);
    expect(find.text('1,331'), findsOneWidget);
    expect(find.text('96% of total'), findsOneWidget);
    expect(find.text('1% conversion from calls'), findsOneWidget);
    expect(find.text('Lead Status Distribution'), findsOneWidget);
    expect(find.text('1,386 total leads'), findsOneWidget);
    await _reveal(tester, 'Call Status Distribution');
    await _reveal(tester, 'Total Tasks');
    expect(find.text('20'), findsOneWidget);
    expect(find.text('6 in progress'), findsOneWidget);
    expect(find.text('Pending Tasks'), findsOneWidget);
    expect(find.text("Today's Follow-ups"), findsOneWidget);
    expect(find.text('None overdue'), findsOneWidget);
    expect(find.text('Conversions'), findsOneWidget);
    await _reveal(tester, 'Team Performance');
    expect(find.text('vinay'), findsOneWidget);
    expect(find.text('12 calls · 0 answered'), findsOneWidget);
    expect(find.text('1↗'), findsOneWidget);
    await _reveal(tester, 'Varma garu');
    expect(find.text('Overdue'), findsOneWidget);
    await _reveal(tester, 'No upcoming birthdays');
  });

  testWidgets('ase employees open into user details', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'first_name': 'Jammu',
              'last_name': 'Vaishnavi',
              'username': 'jammu_employee_33',
              'email': 'vaishnavijammu627@gmail.com',
              'phone': '8386105157',
              'role': 'employee',
              'designation': 'Business development associate',
              'joining_date': '2026-10-11',
              'is_active': true,
              'manager_name': 'ASE',
              'company_info': {'id': 2, 'name': 'ASE Technologies'},
              'team_info': {'marketing_category': 'cre'},
              'present_address': 'Maddilapalem visakhapatnam',
              'permanent_address': 'Maddilapalem visakhapatnam',
              'blood_group': 'A+',
              'aadhar_number': '658779796640',
              'bank_name': 'HDFC',
              'bank_account_number': '50100832622839',
              'bank_ifsc': 'HDFC0006187',
              'emergency_contact1_name': 'Harikrishna',
              'emergency_contact1_relation': 'Father',
              'emergency_contact1_phone': '7093703320',
            },
            {
              'first_name': 'Shivani',
              'last_name': 'Sangaru',
              'username': 'shivani_manager_08',
              'email': 'shivani@example.com',
              'role': 'manager',
              'is_active': true,
              'company_info': {'id': 1, 'name': 'Eswari Group'},
            },
          ],
        },
      },
    );
    expect(snapshot.peopleIn('ASE Technologies').single.bankName, 'HDFC');
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();

    expect(find.text('ASE Technologies — Employees'), findsOneWidget);
    expect(find.text('Jammu Vaishnavi'), findsOneWidget);
    expect(find.textContaining('vaishnavijammu627@gmail.com'), findsOneWidget);
    expect(find.textContaining('CRE'), findsOneWidget);
    expect(find.text('Shivani Sangaru'), findsNothing);
    expect(find.text('Add User'), findsNothing);
    expect(find.text('Edit User'), findsNothing);

    await tester.tap(find.text('Jammu Vaishnavi'));
    await tester.pumpAndSettle();
    expect(find.text('User Details'), findsNothing);
    expect(find.text('View complete user information'), findsNothing);
    expect(find.text('@jammu_employee_33'), findsOneWidget);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.scrollUntilVisible(
      find.text('Present Address'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Maddilapalem visakhapatnam'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text('Oct 11, 2026'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Business development associate'), findsWidgets);
    expect(find.text('Oct 11, 2026'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('HDFC'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('HDFC'), findsOneWidget);
    expect(find.text('Harikrishna — Father'), findsOneWidget);
    expect(find.text('Edit User'), findsNothing);
    await tester.scrollUntilVisible(
      find.byTooltip('Close'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('@jammu_employee_33'), findsNothing);

    await tester.tap(find.text('All Roles'));
    await tester.pumpAndSettle();
    expect(find.text('Company'), findsNothing);
    await tester.tap(find.text('Manager'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No users found'), findsOneWidget);
  });

  testWidgets('group employees stay inside Eswari Group', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'first_name': 'Lakshmi',
              'last_name': 'Ummidi',
              'username': 'lakshmi_employee_12',
              'email': 'lakshmi@eswarigroup.com',
              'phone': '9000000001',
              'role': 'employee',
              'designation': 'Site coordinator',
              'joining_date': '2026-03-02',
              'is_active': true,
              'manager_name': 'Ravi',
              'present_address':
                  '51-13-41, kranthi nagar, satyam junction, Visakhapatnam',
              'permanent_address':
                  '19-151-1, Simhadripuram Colony, HB Colony, Visakhapatnam',
              'company_info': {'id': 1, 'name': 'Eswari Group'},
            },
            {
              'first_name': 'Jammu',
              'last_name': 'Vaishnavi',
              'username': 'jammu_employee_33',
              'email': 'vaishnavijammu627@gmail.com',
              'role': 'employee',
              'is_active': true,
              'company_info': {'id': 2, 'name': 'ASE Technologies'},
              'team_info': {'marketing_category': 'cre'},
            },
          ],
        },
      },
    );
    expect(snapshot.peopleIn('Eswari Group').single.company, 'Eswari Group');
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Employees'), findsOneWidget);
    expect(find.text('Lakshmi Ummidi'), findsOneWidget);
    expect(find.textContaining('lakshmi@eswarigroup.com'), findsOneWidget);
    expect(find.textContaining('Eswari Group'), findsWidgets);
    expect(find.text('Jammu Vaishnavi'), findsNothing);
    expect(find.text('CRE'), findsNothing);
    expect(find.text('Add User'), findsNothing);
    expect(find.text('Edit User'), findsNothing);

    await tester.tap(find.text('Lakshmi Ummidi'));
    await tester.pumpAndSettle();
    expect(find.text('User Details'), findsNothing);
    expect(find.text('View complete user information'), findsNothing);
    expect(find.text('@lakshmi_employee_12'), findsOneWidget);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.scrollUntilVisible(
      find.text('51-13-41, kranthi nagar, satyam junction, Visakhapatnam'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.text('51-13-41, kranthi nagar, satyam junction, Visakhapatnam'),
      findsOneWidget,
    );
    expect(
      find.text('19-151-1, Simhadripuram Colony, HB Colony, Visakhapatnam'),
      findsOneWidget,
    );
    expect(find.text('Not provided'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Mar 02, 2026'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Site coordinator'), findsWidgets);
    expect(find.text('Mar 02, 2026'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('Edit User'), findsNothing);
    await tester.scrollUntilVisible(
      find.byTooltip('Close'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('@lakshmi_employee_12'), findsNothing);

    await tester.tap(find.text('All Roles'));
    await tester.pumpAndSettle();
    expect(find.text('Company'), findsNothing);
    await tester.tap(find.text('Manager'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No users found'), findsOneWidget);
  });

  testWidgets('capital employees stay inside Eswari Capital', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'first_name': 'Meher',
              'last_name': 'Prasad',
              'username': 'meher_capital',
              'email': 'meher@eswaricapital.com',
              'phone': '9000000011',
              'role': 'employee',
              'designation': 'Loan officer',
              'joining_date': '2026-04-08',
              'is_active': true,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
            {
              'first_name': 'Lakshmi',
              'last_name': 'Ummidi',
              'username': 'lakshmi_employee_12',
              'email': 'lakshmi@eswarigroup.com',
              'role': 'employee',
              'is_active': true,
              'company_info': {'id': 1, 'name': 'Eswari Group'},
            },
          ],
        },
      },
    );
    expect(
      snapshot.peopleIn('Eswari Capital').single.company,
      'Eswari Capital',
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Employees'), findsOneWidget);
    expect(find.text('Meher Prasad'), findsOneWidget);
    expect(find.textContaining('meher@eswaricapital.com'), findsOneWidget);
    expect(find.textContaining('Eswari Capital'), findsWidgets);
    expect(find.text('Lakshmi Ummidi'), findsNothing);
    expect(find.text('Add User'), findsNothing);
    expect(find.text('Edit User'), findsNothing);

    await tester.tap(find.text('Meher Prasad'));
    await tester.pumpAndSettle();
    expect(find.text('@meher_capital'), findsOneWidget);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.scrollUntilVisible(
      find.text('Apr 08, 2026'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Loan officer'), findsWidgets);
    expect(find.text('Apr 08, 2026'), findsOneWidget);
    expect(find.text('Edit User'), findsNothing);
    await tester.scrollUntilVisible(
      find.byTooltip('Close'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All Roles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manager'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No users found'), findsOneWidget);
  });

  testWidgets('system employees list every company', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'id': 4,
              'first_name': 'Lakshmi',
              'last_name': 'Ummidi',
              'email': 'lakshmi@eswarigroup.com',
              'phone': '9000000001',
              'role': 'employee',
              'is_active': true,
              'company': 1,
              'company_info': {'id': 1, 'name': 'Eswari Group'},
            },
            {
              'id': 8,
              'first_name': 'Jammu',
              'last_name': 'Vaishnavi',
              'email': 'vaishnavi@ase.com',
              'role': 'employee',
              'is_active': true,
              'company': 2,
              'company_info': {'id': 2, 'name': 'ASE Technologies'},
            },
            {
              'id': 7,
              'first_name': 'Meher',
              'last_name': 'Prasad',
              'email': 'meher@eswaricapital.com',
              'role': 'manager',
              'is_active': true,
              'company': 3,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SYSTEM MANAGEMENT'));
    await tester.tap(find.text('SYSTEM MANAGEMENT'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Employees'));
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();

    expect(find.text('System — Employees'), findsOneWidget);
    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Lakshmi Ummidi'), findsOneWidget);
    expect(find.textContaining('lakshmi@eswarigroup.com'), findsOneWidget);
    expect(find.text('Jammu Vaishnavi'), findsOneWidget);
    expect(find.text('Meher Prasad'), findsOneWidget);
    expect(find.textContaining('Eswari Group'), findsOneWidget);
    expect(find.textContaining('ASE Technologies'), findsOneWidget);
    expect(find.textContaining('Eswari Capital'), findsOneWidget);
    expect(find.text('Add User'), findsNothing);
    expect(find.text('Edit User'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.text('All Roles'));
    await tester.pumpAndSettle();
    expect(find.text('Company'), findsOneWidget);
    await tester.tap(find.widgetWithText(ConnectsFilterChip, 'Eswari Capital'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();

    expect(find.text('All (1)'), findsOneWidget);
    expect(find.text('Meher Prasad'), findsOneWidget);
    expect(find.text('Lakshmi Ummidi'), findsNothing);
    expect(find.text('Jammu Vaishnavi'), findsNothing);
  });

  test('pending users keep the approval fields', () {
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari'},
      },
      feeds: {
        'pending': {
          'count': 1,
          'users': [
            {
              'id': 21,
              'first_name': 'Meher',
              'last_name': 'Prasad',
              'username': 'meher',
              'email': 'meher@eswaricapital.com',
              'phone': '9000000007',
              'role': 'employee',
              'designation': 'Loan officer',
              'is_active': false,
              'pending_approval': true,
              'company': 3,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
              'joining_date': '2026-11-16',
              'created_at': '2026-11-16T20:00:00Z',
            },
          ],
        },
      },
    );
    final person = snapshot.pendingUsers.single;
    expect(person.name, 'Meher Prasad');
    expect(person.role, 'Employee');
    expect(person.active, isFalse);
    expect(person.status, 'pending');
    expect(person.company, 'Eswari Capital');
    expect(person.joiningDate, DateTime(2026, 11, 16));
    expect(person.createdAt, DateTime.parse('2026-11-16T20:00:00Z'));
  });

  testWidgets('pending users show the approval queue', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> open(AdminSnapshot snapshot) async {
      final model = AppModel()
        ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
        ..adminSnapshot = snapshot;
      await tester.pumpWidget(
        AppScope(model: model, child: const ConnectsApp()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('SYSTEM MANAGEMENT'));
      await tester.tap(find.text('SYSTEM MANAGEMENT'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Pending Users'));
      await tester.tap(find.text('Pending Users'));
      await tester.pumpAndSettle();
    }

    await open(
      AdminSnapshot.parse(
        login: const {
          'user': {'first_name': 'Eswari'},
        },
        feeds: const {
          'pending': {'count': 0, 'users': []},
        },
      ),
    );
    expect(find.text('System — Pending Users'), findsOneWidget);
    expect(find.text('Users Pending Approval'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('All Caught Up!'), findsOneWidget);
    expect(
      find.text('No users pending approval at the moment'),
      findsOneWidget,
    );
    expect(find.text('Approve'), findsNothing);
    expect(find.text('Reject'), findsNothing);
    expect(find.text('Enable'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);

    final created = DateTime.parse('2026-11-16T20:00:00Z').toLocal();
    await open(
      AdminSnapshot.parse(
        login: const {
          'user': {'first_name': 'Eswari'},
        },
        feeds: {
          'pending': {
            'count': 1,
            'users': [
              {
                'id': 21,
                'first_name': 'Meher',
                'last_name': 'Prasad',
                'username': 'meher',
                'email': 'meher@eswaricapital.com',
                'phone': '9000000007',
                'role': 'hr',
                'designation': 'Loan officer',
                'is_active': false,
                'pending_approval': true,
                'company_info': {'id': 3, 'name': 'Eswari Capital'},
                'joining_date': '2026-11-16',
                'created_at': '2026-11-16T20:00:00Z',
              },
            ],
          },
        },
      ),
    );
    expect(find.text('System — Pending Users'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Meher Prasad'), findsOneWidget);
    expect(find.text('Hr'), findsOneWidget);
    expect(find.text('Pending Approval'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.textContaining('@meher'), findsOneWidget);
    expect(find.textContaining('meher@eswaricapital.com'), findsOneWidget);
    expect(find.text('9000000007'), findsOneWidget);
    expect(find.text('Loan officer'), findsOneWidget);
    expect(
      find.textContaining('Joining ${formatFullDate(DateTime(2026, 11, 16))}'),
      findsOneWidget,
    );
    expect(find.textContaining('Eswari Capital'), findsOneWidget);
    expect(find.textContaining('Created ${formatFullDate(created)}'), findsOneWidget);
    expect(find.text('All Caught Up!'), findsNothing);
    expect(find.byTooltip('Approve'), findsOneWidget);
    expect(find.byTooltip('Reject'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(AdminPendingUsers), findsOneWidget);
  });

  test('companies keep an inactive flag from the website strings', () {
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari'},
      },
      feeds: {
        'companies': [
          {
            'id': 2,
            'name': 'ASE Technologies',
            'code': 'ASE',
            'is_active': 'True',
            'logo_url': 'http://eswariconnects.com/media/ase.png',
          },
          {
            'id': 3,
            'name': 'Eswari Capital',
            'code': 'ESWARI_CAP',
            'is_active': 'false',
          },
        ],
      },
    );
    expect(snapshot.companies.first.active, isTrue);
    expect(snapshot.companies.first.logoUrl, startsWith('https://'));
    expect(snapshot.companies.last.active, isFalse);
    expect(snapshot.companies.last.code, 'ESWARI_CAP');
  });

  testWidgets('companies list every company', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari'},
      },
      feeds: {
        'companies': [
          {
            'id': 2,
            'name': 'ASE Technologies',
            'code': 'ASE',
            'is_active': true,
          },
          {
            'id': 3,
            'name': 'Eswari Capital',
            'code': 'ESWARI_CAP',
            'is_active': true,
          },
          {
            'id': 1,
            'name': 'Eswari Group',
            'code': 'ESWARI',
            'is_active': false,
          },
        ],
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SYSTEM MANAGEMENT'));
    await tester.tap(find.text('SYSTEM MANAGEMENT'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Companies'));
    await tester.tap(find.text('Companies'));
    await tester.pumpAndSettle();

    expect(find.text('System — Companies'), findsOneWidget);
    expect(find.text('Company Management'), findsNothing);
    expect(find.text('Manage companies and their settings'), findsNothing);
    expect(
      find.text('View and manage all companies in the system'),
      findsNothing,
    );
    expect(find.text('ASE Technologies'), findsOneWidget);
    expect(find.text('ASE'), findsOneWidget);
    expect(find.text('Eswari Capital'), findsOneWidget);
    expect(find.text('ESWARI_CAP'), findsOneWidget);
    expect(find.text('Eswari Group'), findsOneWidget);
    expect(find.text('ESWARI'), findsOneWidget);
    expect(find.text('Inactive'), findsWidgets);
    expect(find.text('Add Company'), findsNothing);
    expect(find.byTooltip('Add company'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsWidgets);
    await closeActions(tester);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(AdminCompanies), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'eswari_cap');
    await tester.pumpAndSettle();
    expect(find.text('Eswari Capital'), findsOneWidget);
    expect(find.text('ASE Technologies'), findsNothing);
    expect(find.text('Eswari Group'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(
      find.text('No companies found matching your search'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    expect(find.text('Status'), findsOneWidget);
    await tester.tap(find.widgetWithText(ConnectsFilterChip, 'Inactive'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('Eswari Group'), findsOneWidget);
    expect(find.text('ASE Technologies'), findsNothing);
    expect(find.text('Eswari Capital'), findsNothing);

    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ConnectsFilterChip, 'Active'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('ASE Technologies'), findsOneWidget);
    expect(find.text('Eswari Capital'), findsOneWidget);
    expect(find.text('Eswari Group'), findsNothing);
  });

  test('branding keeps the saved colours', () {
    final branding = AppBranding.fromJson({
      'app_name': 'CONNECTS',
      'logo_url': '/media/branding/logo.png',
      'favicon_url': 'http://eswariconnects.com/media/branding/favicon.png',
      'primary_color': '210 75% 36%',
      'accent_color': '#22A8C3',
      'sidebar_color': '260 55% 15%',
      'custom_css': '.side { color: red; }',
    });
    expect(branding.name, 'CONNECTS');
    expect(
      branding.logoUrl,
      'https://eswariconnects.com/media/branding/logo.png',
    );
    expect(branding.faviconUrl, startsWith('https://'));
    expect(AppBranding.labelOf(branding.primary), '#175ca1');
    expect(AppBranding.labelOf(branding.accent), '#22a8c3');
    expect(branding.customCss, '.side { color: red; }');

    final wrapped = AppBranding.fromJson({
      'settings': {'app_name': 'CONNECTS', 'primary_color': '#174da1'},
    });
    expect(wrapped.name, 'CONNECTS');
    expect(AppBranding.labelOf(wrapped.primary), '#174da1');
  });

  testWidgets('branding shows the global and company marks', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final companies = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari'},
      },
      feeds: {
        'companies': [
          {
            'id': 2,
            'name': 'ASE Technologies',
            'code': 'ASE',
            'is_active': true,
            'logo_url': 'https://eswariconnects.com/media/ase.png',
          },
          {
            'id': 3,
            'name': 'Eswari Capital',
            'code': 'ESWARI_CAP',
            'is_active': true,
          },
        ],
      },
    ).companies;

    await tester.pumpWidget(
      AppScope(
        model: AppModel(),
        child: MaterialApp(
          theme: ConnectsTheme.light,
          home: Scaffold(
            body: AdminBranding(
              companies: companies,
              load: () async => AppBranding.fromJson({
                'app_name': 'CONNECTS',
                'primary_color': '210 75% 36%',
                'accent_color': '#22a8c3',
                'sidebar_color': '#211339',
                'custom_css': '',
              }),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Global Branding'), findsOneWidget);
    expect(find.text('Application Name'), findsOneWidget);
    expect(find.text('CONNECTS'), findsOneWidget);
    expect(find.text('Logo'), findsOneWidget);
    expect(find.text('Favicon'), findsOneWidget);
    expect(find.text('#175ca1'), findsOneWidget);
    expect(find.text('#22a8c3'), findsOneWidget);
    expect(find.text('#211339'), findsOneWidget);
    expect(find.text('Upload Logo'), findsNothing);
    expect(find.text('Upload Favicon'), findsNothing);
    expect(find.text('Save Branding Settings'), findsNothing);
    expect(find.text('Reset Colors'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Company Branding'));
    await tester.pumpAndSettle();
    expect(find.text('Code: ASE'), findsOneWidget);
    expect(
      find.textContaining('Employees and managers of ASE Technologies'),
      findsOneWidget,
    );
    expect(find.text('Change Logo'), findsNothing);
    expect(find.text('Upload Logo'), findsNothing);

    await tester.tap(find.text('Eswari Capital'));
    await tester.pumpAndSettle();
    expect(find.text('Code: ESWARI_CAP'), findsOneWidget);
    expect(
      find.textContaining('The company name "Eswari Capital"'),
      findsOneWidget,
    );
  });

  testWidgets('system management has no settings page and dark mode is in the drawer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {
          'first_name': 'Eswari',
          'last_name': 'connects',
          'email': 'eswarigroup9@gmail.com',
          'phone': '9666696889',
          'role': 'admin',
        },
      },
      feeds: const {},
    );
    expect(snapshot.phone, '9666696889');
    expect(snapshot.accountRole, 'Admin');

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SYSTEM MANAGEMENT'));
    await tester.tap(find.text('SYSTEM MANAGEMENT'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Compact view'), findsNothing);
    expect(find.text('Auto Refresh'), findsNothing);

    await tester.tap(find.byKey(const Key('dark-mode')));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('SYSTEM MANAGEMENT'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('capital calls list the customer book', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'capitalCalls': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'name': 'Srinivas',
              'phone': '9876543210',
              'email': 'srinivas@example.com',
              'company_name': 'Hyd Traders',
              'call_status': 'pending',
              'interest': 'loan',
              'assigned_to': 7,
              'assigned_to_name': 'Hemanth Kona',
              'notes': 'Wants a home loan',
              'is_converted': false,
            },
            {
              'id': 2,
              'name': 'Anil Kumar',
              'phone': '9000000000',
              'call_status': 'not_interested',
              'interest': 'none',
              'is_converted': true,
            },
          ],
        },
      },
    );
    expect(snapshot.capitalCallRecords, hasLength(2));
    expect(snapshot.capitalCallRecords.first.interestLabel, 'Loan');

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Calls'), findsOneWidget);
    expect(find.text('Srinivas'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('Loan'), findsWidgets);
    expect(find.text('Hemanth Kona'), findsOneWidget);
    expect(find.text('Anil Kumar'), findsOneWidget);
    expect(find.text('Add Call'), findsNothing);
    expect(find.byTooltip('Add call'), findsOneWidget);
    expect(find.byTooltip('Convert to lead'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.text('Import'), findsNothing);
    expect(find.text('Export'), findsNothing);

    await tester.tap(find.text('Srinivas'));
    await tester.pumpAndSettle();
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    expect(find.text('Wants a home loan'), findsOneWidget);
    expect(find.text('Hyd Traders'), findsOneWidget);
    expect(find.text('srinivas@example.com'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('NOT INTERESTED'));
    await tester.pumpAndSettle();
    expect(find.text('Anil Kumar'), findsOneWidget);
    expect(find.text('Srinivas'), findsNothing);
  });

  testWidgets('capital loans list the loan book', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'loans': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'applicant_name': 'Vijay',
              'phone': '9790966916',
              'address': 'Chennai',
              'loan_type': 'personal',
              'loan_amount': '10',
              'status': 'inquiry',
              'assigned_to': 4,
              'assigned_to_name': 'polamarasetty Lahari',
              'created_by_name': 'polamarasetty Lahari',
              'created_at': '2026-08-13T12:00:00Z',
              'updated_at': '2026-08-13T12:00:00Z',
              'notes': 'Called back',
            },
            {
              'id': 2,
              'applicant_name': 'Gunjan gala',
              'phone': '9448165721',
              'loan_type': 'business',
              'loan_amount': '500000',
              'tenure_months': 36,
              'interest_rate': '10.5',
              'bank_name': 'SBI',
              'status': 'approved',
              'assigned_to_name': 'Hemanth Kona',
            },
          ],
        },
      },
    );
    expect(snapshot.loanRecords, hasLength(2));
    expect(snapshot.loanRecords.first.typeLabel, 'Personal');
    expect(snapshot.loanRecords.last.typeName, 'Business Loan');
    expect(snapshot.loanRecords.last.tenureLabel, '36 months (3 years)');

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Loans'), findsOneWidget);
    expect(find.text('Vijay'), findsOneWidget);
    expect(find.text('9790966916'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);
    expect(find.text('₹10'), findsOneWidget);
    expect(find.text('polamarasetty Lahari'), findsOneWidget);
    expect(find.text('Gunjan gala'), findsOneWidget);
    expect(find.text('₹5,00,000'), findsOneWidget);
    expect(find.textContaining('SBI'), findsOneWidget);
    expect(find.text('2 loans'), findsOneWidget);
    expect(find.text('Add Loan'), findsNothing);
    expect(find.byTooltip('Add loan'), findsOneWidget);
    expect(find.text('Import'), findsNothing);
    expect(find.text('Export'), findsNothing);
    expect(find.text('Template'), findsNothing);
    await openActions(tester);
    expect(find.byTooltip('Delete'), findsWidgets);
    await closeActions(tester);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.byTooltip('Import loans'));
    await tester.pumpAndSettle();
    expect(find.text('Import loans'), findsOneWidget);
    expect(find.text('Applicant name (required)'), findsOneWidget);
    expect(find.text('Choose file'), findsOneWidget);
    expect(find.byKey(const ValueKey('bulk-import-send')), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gunjan gala'));
    await tester.pumpAndSettle();
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    expect(find.text('Business Loan'), findsOneWidget);
    expect(find.text('36 months (3 years)'), findsOneWidget);
    expect(find.text('10.5% per annum'), findsOneWidget);
    expect(find.text('₹16,251.22'), findsOneWidget);
    expect(find.text('₹5,85,043.98'), findsOneWidget);
    expect(find.text('₹85,043.98'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vijay'));
    await tester.pumpAndSettle();
    expect(find.text('Chennai'), findsOneWidget);
    expect(find.text('Called back'), findsOneWidget);
    expect(find.text('13 Aug 2026'), findsWidgets);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rejected'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Show results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No loans found'), findsOneWidget);
    expect(find.text('Vijay'), findsNothing);
  });

  testWidgets('capital services list the service book', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'services': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'client_name': 'Banka Aravind',
              'phone': '9989338323',
              'email': 'aravindkumar0877@gmail.com',
              'service_type': 'other',
              'service_type_display': 'Other',
              'status': 'inquiry',
              'pan_number': 'CVSPA6442H',
              'assigned_to': 8,
              'assigned_to_name': 'Lakshmi Ummidi',
              'created_by_name': 'Lakshmi Ummidi',
              'created_at': '2026-11-12T12:00:00Z',
              'updated_at': '2026-11-12T12:00:00Z',
              'notes': 'Cibil Service',
            },
            {
              'id': 2,
              'client_name': 'Shanti',
              'business_name': 'SR Home Foods',
              'phone': '8500815844',
              'service_type': 'gst_registration',
              'status': 'inquiry',
              'assigned_to_name': 'Lakshmi Ummidi',
            },
          ],
        },
      },
    );
    expect(snapshot.serviceRecords, hasLength(2));
    expect(snapshot.serviceRecords.first.category, 'Other');
    expect(snapshot.serviceRecords.last.typeLabel, 'GST Registration (New)');
    expect(snapshot.serviceRecords.last.category, 'GST');

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Services'), findsOneWidget);
    expect(find.text('Banka Aravind'), findsOneWidget);
    expect(find.text('9989338323'), findsOneWidget);
    expect(find.text('Other'), findsWidgets);
    expect(find.text('Shanti'), findsOneWidget);
    expect(find.textContaining('SR Home Foods'), findsOneWidget);
    expect(find.text('GST Registration (New)'), findsOneWidget);
    expect(find.text('Lakshmi Ummidi'), findsWidgets);
    expect(find.text('2 services'), findsOneWidget);
    expect(find.text('Add Service'), findsNothing);
    expect(find.byTooltip('Add service'), findsOneWidget);
    expect(find.text('Import'), findsNothing);
    expect(find.text('Export'), findsNothing);
    expect(find.text('Template'), findsNothing);
    await openActions(tester);
    expect(find.byTooltip('Delete'), findsWidgets);
    await closeActions(tester);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.text('Banka Aravind'));
    await tester.pumpAndSettle();
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    expect(find.text('aravindkumar0877@gmail.com'), findsOneWidget);
    expect(find.text('CVSPA6442H'), findsOneWidget);
    expect(find.text('12 Nov 2026'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Cibil Service'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Cibil Service'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byTooltip('Close'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ConnectsFilterChip, 'GST'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Show results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('Shanti'), findsOneWidget);
    expect(find.text('Banka Aravind'), findsNothing);
  });

  testWidgets('capital tasks list the task book', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const note =
        'Visited the client at Simhachalam, collected the required documents, and returned to the office to submit them.';
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'capitalTasks': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'title': 'Office work',
              'description': note,
              'status': 'completed',
              'priority': 'medium',
              'assigned_to': 9,
              'assigned_to_name': 'POTNURU SAIRAM',
            },
            {
              'id': 2,
              'title': 'Bank visit',
              'description': 'Submitted the required bank documents.',
              'status': 'in_progress',
              'priority': 'high',
              'due_date': '2026-08-14T12:00:00Z',
              'loan': 3,
              'loan_name': 'Vijay',
              'loan_phone': '9790966916',
              'assigned_to_name': 'POTNURU SAIRAM',
            },
          ],
        },
      },
    );
    expect(snapshot.capitalTaskRecords, hasLength(2));
    expect(snapshot.capitalTaskRecords.first.statusLabel, 'Completed');
    expect(snapshot.capitalTaskRecords.last.linkedLoan, isTrue);

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Tasks'), findsOneWidget);
    expect(find.text('Office work'), findsOneWidget);
    expect(find.text(note), findsOneWidget);
    expect(find.textContaining('Medium priority'), findsOneWidget);
    expect(find.text('POTNURU SAIRAM'), findsWidgets);
    expect(find.text('Bank visit'), findsOneWidget);
    expect(find.textContaining('High priority'), findsOneWidget);
    expect(
      find.textContaining(
        'Due ${formatFullDate(DateTime.parse('2026-08-14T12:00:00Z').toLocal())}',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Loan · Vijay'), findsOneWidget);
    expect(find.text('2 tasks'), findsOneWidget);
    expect(find.text('Add Task'), findsNothing);
    expect(find.byTooltip('Add task'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsWidgets);
    expect(find.text('Import'), findsNothing);
    expect(find.text('Export'), findsNothing);
    expect(find.byTooltip('Delete'), findsWidgets);
    await closeActions(tester);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.text('Bank visit'));
    await tester.pumpAndSettle();
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    expect(find.text('9790966916'), findsOneWidget);
    expect(find.text('Submitted the required bank documents.'), findsWidgets);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ConnectsFilterChip, 'Rejected'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Show results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks found'), findsOneWidget);
    expect(find.text('Office work'), findsNothing);
  });

  test('group calls keep Eswari Group rows only', () {
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari'},
      },
      feeds: {
        'groupCalls': {
          'count': 4,
          'results': [
            {'id': 1, 'phone': '9000000001', 'company': 1},
            {'id': 2, 'phone': '9000000002', 'company': 2},
            {
              'id': 3,
              'phone': '9000000003',
              'company_detail': {'id': 3, 'name': 'Eswari Capital'},
            },
            {'id': 4, 'phone': '9000000004'},
          ],
        },
      },
    );
    expect(snapshot.groupCallRecords.map((call) => call.phone), [
      '9000000001',
      '9000000004',
    ]);
  });

  testWidgets('group calls filter the call book', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 9, 15);
    final yesterday = today.subtract(const Duration(days: 1));
    String stamp(DateTime value) {
      final hour = value.hour.toString().padLeft(2, '0');
      final minute = value.minute.toString().padLeft(2, '0');
      final day = value.day.toString().padLeft(2, '0');
      return '${monthShort[value.month - 1]} $day, $hour:$minute';
    }

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'groupCalls': {
          'count': 3,
          'results': [
            {
              'id': 1,
              'name': 'Ravi Site',
              'phone': '9000000001',
              'call_status': 'answered',
              'assigned_to': 12,
              'assigned_to_name': 'Ravi',
              'call_date': today.toIso8601String(),
              'is_converted': false,
            },
            {
              'id': 2,
              'name': 'Pending Plot',
              'phone': '9000000002',
              'call_status': 'pending',
              'call_date': today.toIso8601String(),
              'is_converted': false,
            },
            {
              'id': 3,
              'name': 'Old Lead',
              'phone': '9000000003',
              'call_status': 'not_answered',
              'assigned_to_name': 'Shivani',
              'call_date': yesterday.toIso8601String(),
              'is_converted': true,
              'notes': 'Asked for a site visit.',
            },
          ],
        },
      },
    );
    expect(snapshot.groupCallRecords, hasLength(3));
    expect(snapshot.groupCallRecords.first.calledOn(today), isTrue);
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Calls'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('9000000001'), findsOneWidget);
    expect(find.textContaining('Ravi Site'), findsOneWidget);
    expect(find.text('Answered'), findsWidgets);
    expect(find.text('Called ${stamp(today)}'), findsWidgets);
    expect(find.text('Lead'), findsOneWidget);
    expect(find.text('Convert to Lead'), findsNothing);
    expect(find.byTooltip('Add call'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.byTooltip('Edit'), findsWidgets);
    await closeActions(tester);

    await tester.tap(find.textContaining('Old Lead'));
    await tester.pumpAndSettle();
    expect(find.text('Asked for a site visit.'), findsOneWidget);
    expect(find.text('Shivani'), findsWidgets);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    expect(find.text('Convert to Lead'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(filterBar('All status · All calls · All assignees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Busy'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No calls found'), findsOneWidget);
  });

  testWidgets('group leads stay inside Eswari Group', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'groupLeads': {
          'count': 3,
          'results': [
            {
              'id': 9,
              'name': 'Srinivas garu Hyd',
              'phone': '8898898181',
              'email': 'srinivas@example.com',
              'address': 'Hyd',
              'requirement_type': 'apartment',
              'bhk_requirement': 2,
              'budget_min': 0,
              'budget_max': 0,
              'source': 'call',
              'status': 'new',
              'company': 1,
              'assigned_projects': [4, 5],
              'assigned_to_detail': {
                'id': 12,
                'first_name': 'Rahul',
                'last_name': 'Akula',
              },
              'created_by_detail': {
                'id': 12,
                'first_name': 'Rahul',
                'last_name': 'Akula',
              },
              'created_at': '2026-11-13T10:00:00+05:30',
              'updated_at': '2026-11-13T10:00:00+05:30',
              'is_converted': false,
            },
            {
              'id': 10,
              'name': 'Other Co',
              'phone': '9000000099',
              'status': 'hot',
              'company': 2,
            },
            {
              'id': 11,
              'name': 'Warm Plot',
              'phone': '9000000011',
              'status': 'warm',
              'company': 1,
              'source': 'walk_in',
            },
          ],
        },
        'projects': {
          'results': [
            {'id': 4, 'name': 'NEW RESIDENCY'},
            {'id': 5, 'name': 'HARI HARA RESIDENCY'},
          ],
        },
      },
    );
    expect(snapshot.groupLeadRecords, hasLength(2));
    expect(snapshot.groupLeadRecords.first.projectIds, [4, 5]);
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leads'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Leads'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Srinivas garu Hyd'), findsOneWidget);
    expect(find.textContaining('NEW RESIDENCY, HARI HARA RESIDENCY'), findsOneWidget);
    expect(find.textContaining('₹0'), findsNothing);
    expect(find.text('Rahul Akula'), findsOneWidget);
    expect(find.text('9000000099'), findsNothing);
    expect(find.text('Import'), findsNothing);
    expect(find.text('Add Lead'), findsNothing);
    expect(find.byTooltip('Add lead'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Convert to task'), findsWidgets);
    expect(find.text('Convert'), findsNothing);
    expect(find.byTooltip('Edit'), findsWidgets);
    await closeActions(tester);

    await tester.tap(find.text('Srinivas garu Hyd'));
    await tester.pumpAndSettle();
    expect(find.text('8898898181'), findsWidgets);
    expect(find.text('Phone Call'), findsOneWidget);
    expect(find.text('Apartment'), findsOneWidget);
    expect(find.text('2 BHK'), findsOneWidget);
    expect(find.text('Convert'), findsNothing);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(
      filterBar('All status · All leads · All projects · All users'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not Interested'));
    await tester.scrollUntilVisible(
      find.text('Show results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No leads found'), findsOneWidget);
  });

  testWidgets('ase calls open into the call log', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'aseStats': {
          'total': 2151,
          'by_call_status': {
            'answered': {'count': 273, 'label': 'Answered'},
          },
        },
        'aseFollowUps': {'count': 0},
        'aseCalls': {
          'count': 2151,
          'results': [
            {
              'id': 9,
              'name': 'Akshaya IVF',
              'phone': '8885559769',
              'call_status': 'not_answered',
              'assigned_to_name': 'DASARI AKANKSHA VINCY',
              'service_interests_display': ['GEO'],
              'created_at': '2026-11-11T17:35:00',
              'notes': 'Asked for a callback.',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();

    expect(find.text('ASE Calls'), findsOneWidget);
    expect(find.text('273'), findsOneWidget);
    expect(find.text('2151 calls'), findsOneWidget);
    expect(find.text('8885559769'), findsOneWidget);
    expect(find.text('Akshaya IVF'), findsOneWidget);
    expect(find.text('Not Answered'), findsOneWidget);
    expect(find.text('GEO'), findsOneWidget);
    expect(find.text('Nov 11, 05:35 PM'), findsOneWidget);
    expect(find.text('Add Call'), findsNothing);
    expect(find.byTooltip('Add call'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to lead'), findsNothing);
    await closeActions(tester);
    expect(find.text('Convert'), findsNothing);

    await tester.tap(find.text('Akshaya IVF'));
    await tester.pumpAndSettle();
    expect(find.text('Status: Not_answered'), findsOneWidget);
    expect(find.text('Assigned: DASARI AKANKSHA VINCY'), findsOneWidget);
    expect(
      find.text(
        'No call history yet. Status changes are logged automatically.',
      ),
      findsOneWidget,
    );
    expect(find.text('Edit Customer'), findsNothing);
    expect(find.text('Log Call'), findsNothing);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Asked for a callback.'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(filterBar('All status · All assignees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Busy'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No calls found'), findsOneWidget);
  });

  testWidgets('ase calls load the next page at the bottom', (tester) async {
    tester.view.physicalSize = const Size(390, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final first = AseCall(
      id: 1,
      name: 'Akshaya IVF',
      phone: '8885559769',
      status: 'not_answered',
    );
    final second = AseCall(
      id: 2,
      name: 'Life Fertility Clinic',
      phone: '9652252549',
      status: 'busy',
    );

    await tester.pumpWidget(
      AppScope(
        model: AppModel()
          ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123'),
        child: MaterialApp(
          theme: ConnectsTheme.light,
          home: Scaffold(
            body: AdminAseCalls(
              calls: [first],
              total: 2,
              answered: 273,
              followUps: 0,
              loadPage: (query) async {
                if (query.page == 1)
                  return AseCallPage(calls: [first], total: 2);
                return AseCallPage(calls: [second], total: 2);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Life Fertility Clinic'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Life Fertility Clinic'), findsOneWidget);
    expect(find.text('9652252549'), findsOneWidget);
  });

  testWidgets('ase leads open into the lead details', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'aseLeadStats': {
          'total': 1386,
          'by_status': {
            'new': {'count': 1331, 'label': 'New Lead'},
            'demo_done': {'count': 12, 'label': 'Demo Done'},
            'presentation': {'count': 1, 'label': 'Presentation'},
            'quotation': {'count': 12, 'label': 'Quotation'},
          },
        },
        'aseLeads': {
          'count': 1386,
          'results': [
            {
              'id': 4,
              'company_name': 'USHODAYA TOURS AND TRAVELS',
              'contact_person': 'manager',
              'phone': '9490076312',
              'email': 'tours@example.com',
              'status': 'demo_done',
              'priority': 'medium',
              'service_interests': ['social_media'],
              'notes': 'Asked for a demo.',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leads'));
    await tester.pumpAndSettle();

    expect(find.text('ASE Leads'), findsOneWidget);
    expect(find.text('1386'), findsOneWidget);
    expect(find.text('1331'), findsOneWidget);
    expect(find.text('USHODAYA TOURS AND TRAVELS'), findsOneWidget);
    expect(find.text('9490076312'), findsOneWidget);
    expect(find.text('Demo Done'), findsOneWidget);
    expect(find.text('Social Media Marketing'), findsOneWidget);
    expect(find.text('Add Lead'), findsNothing);
    expect(find.byTooltip('Add lead'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Delete'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to task'), findsNothing);
    await closeActions(tester);

    await tester.tap(find.text('USHODAYA TOURS AND TRAVELS'));
    await tester.pumpAndSettle();
    expect(find.text('tours@example.com'), findsOneWidget);
    expect(find.text('Asked for a demo.'), findsOneWidget);
    expect(find.text('Add Note'), findsNothing);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(filterBar('All status · All priority · All industries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No leads found'), findsOneWidget);
  });

  testWidgets('ase tasks open into the task details', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'aseTasks': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'title': 'call varahi developers tuesday',
              'status': 'pending',
              'task_type': 'call',
              'priority': 'medium',
              'assigned_to': 9,
              'assigned_to_name': 'bhargav',
              'description': 'Call the developers.',
              'lead_company_name': 'Varahi Developers',
              'lead_phone': '9000000001',
            },
            {
              'id': 2,
              'title': 'send the proposal',
              'status': 'completed',
              'task_type': 'proposal',
              'priority': 'high',
              'assigned_to_name': 'Manasa Konkupudi',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();

    expect(find.text('ASE Tasks'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('call varahi developers tuesday'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('bhargav'), findsOneWidget);
    expect(find.byTooltip('Add task'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsWidgets);
    expect(find.byTooltip('Delete'), findsWidgets);
    await closeActions(tester);
    expect(find.text('Mark Complete'), findsNothing);

    await tester.tap(find.text('call varahi developers tuesday'));
    await tester.pumpAndSettle();
    expect(find.text('Call the developers.'), findsOneWidget);
    expect(find.text('9000000001'), findsOneWidget);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(filterBar('All status · All priority · All types'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Email'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks found'), findsOneWidget);
  });

  testWidgets('ase reports show the team, book, and this month of leave', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'aseLeadStats': {'total': 1386},
        'aseStats': {'total': 2151},
        'users': {
          'results': [
            {
              'id': 1,
              'first_name': 'vikas',
              'role': 'employee',
              'company_info': {'name': 'ASE Technologies'},
            },
            {
              'id': 2,
              'first_name': 'Naga',
              'last_name': 'Keerthi',
              'role': 'manager',
              'company_info': {'name': 'ASE Technologies'},
            },
            {
              'id': 3,
              'first_name': 'Sai',
              'last_name': 'Prasad',
              'role': 'employee',
              'company_info': {'name': 'ASE Technologies'},
            },
            {
              'id': 4,
              'first_name': 'Eswari',
              'role': 'admin',
              'company_info': {'name': 'ASE Technologies'},
            },
          ],
        },
        'leaves': {
          'results': [
            {
              'user': 1,
              'user_name': 'vikas',
              'user_role': 'employee',
              'status': 'approved',
              'start_date': '${now.year}-$month-02',
              'end_date': '${now.year}-$month-02',
            },
            {
              'user': 2,
              'user_name': 'Naga Keerthi',
              'user_role': 'manager',
              'status': 'approved',
              'start_date': '2020-01-01',
              'end_date': '2020-01-01',
            },
            {
              'user': 1,
              'user_name': 'vikas',
              'user_role': 'employee',
              'status': 'pending',
              'start_date': '${now.year}-$month-03',
              'end_date': '${now.year}-$month-03',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('ASE Reports'), findsOneWidget);
    expect(find.text('3'), findsWidgets);
    expect(find.text('1 manager, 2 employees'), findsOneWidget);
    expect(find.text('1386'), findsWidgets);
    expect(find.text('2151'), findsWidgets);
    await _reveal(tester, 'All time');
    await _reveal(tester, 'vikas');
    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('Perfect attendance this month!'), findsNothing);
    expect(find.text('Export'), findsNothing);
  });

  testWidgets('ase activity lists the log and filters by module', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'activity': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'user_name': 'Lakshmi Ummidi',
              'module': 'leaves',
              'action': 'created',
              'details': 'created leave request (casual)',
              'created_at': '2026-11-02T20:36:00+05:30',
            },
            {
              'id': 2,
              'user_name': 'DASARI AKANKSHA VINCY',
              'module': 'customers',
              'action': 'updated',
              'details': 'updated a customer',
              'created_at': '2026-11-11T10:00:00+05:30',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ASE TECHNOLOGIES'));
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(find.text('ASE Activity'), findsOneWidget);
    expect(find.text('Showing 2 of 2 activities'), findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Customers (1)'), findsOneWidget);
    expect(find.text('Leaves (1)'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lakshmi Ummidi'), findsOneWidget);
    expect(
      find.textContaining('created leave request (casual)'),
      findsOneWidget,
    );
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Edit'), findsNothing);

    await tester.ensureVisible(filterBar('All modules · All actions'));
    await tester.pumpAndSettle();
    await tester.tap(filterBar('All modules · All actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leads'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No activities found'), findsOneWidget);
    expect(find.text('Showing 0 of 2 activities'), findsOneWidget);
  });

  testWidgets('group activity stays inside Eswari Group', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'groupActivity': {
          'count': 3,
          'results': [
            {
              'id': 1,
              'user_name': 'Lakshmi Ummidi',
              'module': 'leaves',
              'action': 'created',
              'details': 'created leave request (casual)',
              'company': 1,
              'created_at': '2026-11-14T10:22:00+05:30',
            },
            {
              'id': 2,
              'user_name': 'Shivani Sangaru',
              'module': 'leads',
              'action': 'created',
              'details': 'created lead "John Doe"',
              'company': 1,
              'created_at': '2026-11-14T10:15:00+05:30',
            },
            {
              'id': 3,
              'user_name': 'Other Company',
              'module': 'leads',
              'action': 'deleted',
              'details': 'deleted an ASE lead',
              'company': 2,
              'created_at': '2026-11-14T09:00:00+05:30',
            },
          ],
        },
      },
    );
    expect(snapshot.groupActivityRecords, hasLength(2));

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Activity'));
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Activity'), findsOneWidget);
    expect(find.text('Showing 2 of 2 activities'), findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Leads (1)'), findsOneWidget);
    expect(find.text('Leaves (1)'), findsOneWidget);
    expect(find.text('Customers (0)'), findsOneWidget);
    expect(find.text('Other Company'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lakshmi Ummidi'), findsOneWidget);
    expect(
      find.textContaining('created leave request (casual)'),
      findsOneWidget,
    );

    await tester.tap(find.text('Leads (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Leads Activities'), findsOneWidget);
    expect(find.textContaining('Shivani Sangaru'), findsOneWidget);
    expect(find.textContaining('Lakshmi Ummidi'), findsNothing);
  });

  test('group conversion keeps the website figures', () {
    final report = GroupConversion.fromJson(
      rate: {
        'total_customers': 333,
        'converted_customers': 3,
        'conversion_rate': 0.9,
      },
      users: {
        'users': [
          {
            'user_name': 'JAHNAVI',
            'converted': 2,
            'conversion_rate': 0.2,
            'total_customers': 1204,
          },
          {
            'user_name': 'Shivani Sangaru',
            'converted': 40,
            'conversion_rate': 2.6,
            'total_customers': 1512,
          },
          {
            'user_id': 3,
            'user_name': 'Extra',
            'converted': 1,
            'total_customers': 10,
          },
          {'user_name': 'Sixth', 'converted': 0, 'total_customers': 4},
          {
            'user_name': 'SAILAJA',
            'converted': 30,
            'conversion_rate': 2.4,
            'total_customers': 1275,
          },
          {
            'user_name': 'Bondada Sravani',
            'converted': 4,
            'conversion_rate': 1.9,
            'total_customers': 206,
          },
          {
            'user_name': 'Bhamidipati Venkata Krishna Avinash',
            'converted': 23,
            'conversion_rate': 19,
            'total_customers': 121,
          },
        ],
      },
      trend: {
        'trend': [
          {'date': '2026-10-18', 'conversions': 1},
          {'date': '2026-11-04', 'conversions': 2},
        ],
      },
    );
    expect(report.pending, 330);
    expect(report.converters, hasLength(5));
    expect(report.converters.first.name, 'Shivani Sangaru');
    expect(report.converters.last.name, 'JAHNAVI');
    expect(report.trend.first.day, DateTime(2026, 10, 18));
    expect(report.trend.last.count, 2);
  });

  testWidgets('group conversion analytics matches the website', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final report = GroupConversion.fromJson(
      rate: {
        'total_customers': 333,
        'converted_customers': 3,
        'conversion_rate': 0.9,
      },
      users: {
        'users': [
          {
            'user_name': 'Shivani Sangaru',
            'converted': 40,
            'conversion_rate': 2.6,
            'total_customers': 1512,
          },
          {
            'user_name': 'SAILAJA',
            'converted': 30,
            'conversion_rate': 2.4,
            'total_customers': 1275,
          },
          {
            'user_name': 'Bhamidipati Venkata Krishna Avinash',
            'converted': 23,
            'conversion_rate': 19.0,
            'total_customers': 121,
          },
          {
            'user_name': 'Bondada Sravani',
            'converted': 4,
            'conversion_rate': 1.9,
            'total_customers': 206,
          },
          {
            'user_name': 'JAHNAVI',
            'converted': 2,
            'conversion_rate': 0.2,
            'total_customers': 1204,
          },
        ],
      },
      trend: {
        'trend': [
          {'date': '2026-10-18', 'conversions': 1},
          {'date': '2026-11-04', 'conversions': 2},
        ],
      },
    );

    await tester.pumpWidget(
      AppScope(
        model: AppModel(),
        child: MaterialApp(
          theme: ConnectsTheme.light,
          home: Scaffold(
            body: AdminGroupAnalytics(load: (from, to) async => report),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final today = dateOnly(DateTime.now());
    final from = today.subtract(const Duration(days: 30));
    String written(DateTime day) =>
        '${monthShort[day.month - 1]} ${day.day}, ${day.year}';
    expect(find.text('${written(from)} – ${written(today)}'), findsOneWidget);
    expect(find.text('0.9%'), findsOneWidget);
    expect(find.text('3 of 333'), findsOneWidget);
    expect(find.text('330'), findsOneWidget);
    expect(find.text('Awaiting'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Into leads'), findsOneWidget);
    expect(find.text('Shivani Sangaru'), findsOneWidget);
    expect(find.text('40 conversions (2.6% rate)'), findsOneWidget);
    expect(find.text('of 1512'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Export'), findsNothing);
    expect(find.text('From'), findsNothing);
    expect(find.text('To'), findsNothing);

    await tester.tap(find.text('${written(from)} – ${written(today)}'));
    await tester.pumpAndSettle();
    expect(find.text('Select date range'), findsOneWidget);
    expect(find.text('From'), findsNothing);
    expect(find.text('To'), findsNothing);
    Navigator.of(tester.element(find.text('Select date range'))).pop();
    await tester.pumpAndSettle();

    expect(find.text('Oct 18'), findsOneWidget);
    expect(find.text('Nov 4'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('JAHNAVI'), 200);
    await tester.pumpAndSettle();
    expect(find.text('2 conversions (0.2% rate)'), findsOneWidget);
    expect(find.text('of 1204'), findsOneWidget);
  });

  testWidgets('group tasks stay inside Eswari Group', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'groupTasks': {
          'count': 3,
          'results': [
            {
              'id': 1,
              'title': 'Task',
              'status': 'family_visit',
              'company': 1,
              'due_date': null,
              'description': 'Callback tomorrow',
              'created_at': '2026-10-14T10:00:00+05:30',
              'updated_at': '2026-10-14T10:00:00+05:30',
              'project_detail': {'id': 8, 'name': 'Akkayapalem'},
              'assigned_to_detail': {
                'id': 4,
                'first_name': 'Bondada',
                'last_name': 'Sravani',
              },
              'lead_detail': {
                'name': 'John Doe',
                'phone': '+1234567890',
                'email': '',
                'source': 'customer_conversion',
                'requirement_type': 'apartment',
                'bhk_requirement': 2,
                'budget_min': 0,
                'budget_max': 0,
              },
            },
            {
              'id': 2,
              'status': 'family_visit',
              'company': 2,
              'lead_detail': {'name': 'Other Co', 'phone': '9000000099'},
            },
            {
              'id': 3,
              'status': 'family_visit',
              'company': 1,
              'due_date': '2026-08-09',
              'project_detail': {'id': 9, 'name': 'Gayathri Arcade'},
              'lead_detail': {'name': 'Satish D', 'phone': '9966282934'},
            },
          ],
        },
      },
    );
    expect(snapshot.groupTaskRecords, hasLength(2));
    expect(snapshot.groupTaskRecords.first.name, 'John Doe');
    expect(snapshot.groupTaskRecords.first.budgetLabel, '-');

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Tasks'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Task'), findsNothing);
    expect(find.text('+1234567890'), findsOneWidget);
    expect(find.text('Akkayapalem'), findsOneWidget);
    expect(find.text('Satish D'), findsOneWidget);
    expect(find.textContaining('Aug 09'), findsOneWidget);
    expect(find.text('9000000099'), findsNothing);
    expect(find.text('2 tasks'), findsOneWidget);
    expect(find.text('Add Task'), findsNothing);
    expect(find.byTooltip('Add task'), findsOneWidget);
    expect(find.text('Import'), findsNothing);
    expect(find.text('Export'), findsNothing);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsWidgets);
    await closeActions(tester);
    expect(find.text('Template'), findsNothing);

    await tester.tap(find.text('John Doe'));
    await tester.pumpAndSettle();
    expect(find.text('Not provided'), findsWidgets);
    expect(find.text('Customer_conversion'), findsWidgets);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.scrollUntilVisible(
      find.text('Apartment'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Apartment'), findsOneWidget);
    expect(find.text('2 BHK'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Callback tomorrow'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('Oct 14, 2026'), findsWidgets);
    expect(find.text('Callback tomorrow'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byTooltip('Close'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(
      filterBar('All status · All projects · All assignees · All dates'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rejected'));
    await tester.scrollUntilVisible(
      find.text('Show results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks found'), findsOneWidget);
  });

  testWidgets('group projects stay inside Eswari Group', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'projects': {
          'count': 2,
          'results': [
            {
              'id': 8,
              'name': 'Akkayapalem',
              'location': 'Akkayapalem',
              'type': 'apartment',
              'status': 'under_construction',
              'company': 1,
              'priceMin': 7550000,
              'priceMax': 7550000,
              'launchDate': '2026-06-01',
              'possessionDate': '2027-02-01',
              'amenities': ['cc camera', 'lift', 'generator'],
              'description': 'Akkayapalem - project for sale 2BHK',
              'towerDetails': 'Total 5 Floors, each floor 2 flats.',
              'availability': 'North 4,5 available',
              'cover_image': '/media/projects/akkayapalem.jpg',
            },
            {
              'id': 9,
              'name': 'Other Project',
              'location': 'Vizag',
              'type': 'villa',
              'status': 'launch',
              'company': 2,
            },
          ],
        },
      },
    );
    expect(snapshot.projectRecords, hasLength(1));
    expect(snapshot.projectRecords.first.priceLabel, '₹75.5 L');
    expect(
      snapshot.projectRecords.first.coverUrl,
      'https://eswariconnects.com/media/projects/akkayapalem.jpg',
    );

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Projects'), findsOneWidget);
    expect(find.text('Akkayapalem'), findsWidgets);
    expect(find.text('Under Construction'), findsOneWidget);
    expect(find.textContaining('Apartment'), findsOneWidget);
    expect(find.textContaining('Apartment  ·  ₹75.5 L'), findsOneWidget);
    expect(find.textContaining('Launch Jun 2026  ·  Possession Feb 2027'), findsOneWidget);
    expect(find.text('Other Project'), findsNothing);
    expect(find.text('1 project'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
    expect(find.byTooltip('Add project'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
    await closeActions(tester);
    expect(find.text('Download'), findsNothing);

    await tester.tap(find.text('Akkayapalem').first);
    await tester.pumpAndSettle();
    expect(find.text('Download'), findsNothing);
    await tester.tap(find.byTooltip('View photo'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close photo'), findsOneWidget);
    await tester.tap(find.byTooltip('Close photo'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close photo'), findsNothing);
    expect(find.text('Akkayapalem'), findsWidgets);
    final opened = tester.getSize(find.byType(DraggableScrollableSheet)).height;
    expect(opened, closeTo(844 * 0.6, 24));
    await tester.scrollUntilVisible(
      find.text('Total 5 Floors, each floor 2 flats.'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Total 5 Floors, each floor 2 flats.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('cc camera'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('cc camera'), findsOneWidget);
    expect(find.text('lift'), findsOneWidget);
    expect(find.text('generator'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Jun 2026'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Jun 2026'), findsOneWidget);
    expect(find.text('Feb 2027'), findsOneWidget);
    expect(find.text('North 4,5 available'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byTooltip('Close'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(filterBar('All status · All types · All locations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ready to Move'));
    await tester.scrollUntilVisible(
      find.text('Show results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No projects found'), findsOneWidget);
  });

  testWidgets('group reports rank the Eswari team and this month of leave', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'id': 1,
              'first_name': 'Nichitha',
              'last_name': 'Kumari',
              'role': 'manager',
              'company_info': {'name': 'Eswari Group'},
            },
            {
              'id': 2,
              'first_name': 'Rama',
              'last_name': 'Devi',
              'role': 'employee',
              'company_info': {'name': 'Eswari Group'},
            },
            {
              'id': 3,
              'first_name': 'Admin',
              'last_name': 'User',
              'role': 'admin',
              'company_info': {'name': 'Eswari Group'},
            },
            {
              'id': 4,
              'first_name': 'Ase',
              'last_name': 'Person',
              'role': 'employee',
              'company_info': {'name': 'ASE Technologies'},
            },
          ],
        },
        'groupLeads': {
          'count': 4,
          'results': [
            {
              'id': 1,
              'name': 'Lead One',
              'company': 1,
              'created_by': 1,
              'created_at': '${now.year}-$month-04T10:00:00+05:30',
            },
            {
              'id': 2,
              'name': 'Lead Two',
              'company': 1,
              'created_by': 1,
              'created_at': '${now.year}-$month-05T10:00:00+05:30',
            },
            {
              'id': 3,
              'name': 'Lead Three',
              'company': 1,
              'created_by': 1,
              'created_at': '2020-01-15T10:00:00+05:30',
            },
            {
              'id': 4,
              'name': 'Lead Four',
              'company': 1,
              'created_by': 2,
              'created_at': '${now.year}-$month-06T10:00:00+05:30',
            },
          ],
        },
        'groupTasks': {
          'count': 3,
          'results': [
            {
              'id': 1,
              'title': 'Visit one',
              'company': 1,
              'status': 'completed',
              'assigned_to': 1,
              'created_at': '${now.year}-$month-04T10:00:00+05:30',
            },
            {
              'id': 2,
              'title': 'Visit two',
              'company': 1,
              'status': 'completed',
              'assigned_to': 1,
              'created_at': '${now.year}-$month-05T10:00:00+05:30',
            },
            {
              'id': 3,
              'title': 'Visit three',
              'company': 1,
              'status': 'in_progress',
              'assigned_to': 2,
              'created_at': '${now.year}-$month-06T10:00:00+05:30',
            },
          ],
        },
        'leaves': {
          'results': [
            {
              'user': 2,
              'user_name': 'Rama Devi',
              'user_role': 'employee',
              'status': 'approved',
              'start_date': '${now.year}-$month-02',
              'end_date': '${now.year}-$month-03',
            },
            {
              'user': 4,
              'user_name': 'Ase Person',
              'user_role': 'employee',
              'status': 'approved',
              'start_date': '${now.year}-$month-08',
              'end_date': '${now.year}-$month-08',
            },
            {
              'user': 1,
              'user_name': 'Nichitha Kumari',
              'user_role': 'manager',
              'status': 'pending',
              'start_date': '${now.year}-$month-09',
              'end_date': '${now.year}-$month-09',
            },
          ],
        },
      },
    );
    expect(snapshot.groupLeadRecords.first.createdById, 1);

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI GROUP'));
    await tester.tap(find.text('ESWARI GROUP'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reports'));
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Group — Reports'), findsOneWidget);
    expect(find.text('1 manager, 1 employee'), findsOneWidget);
    expect(find.text('2 completed'), findsOneWidget);
    expect(find.text('Admin User'), findsNothing);
    expect(find.text('Ase Person'), findsNothing);
    await _reveal(tester, 'Completed Tasks: 2');
    await _reveal(tester, 'Completed Tasks: 0');
    await _reveal(tester, '2 days');
    expect(find.text('Rama Devi'), findsWidgets);
    expect(find.text('Perfect attendance this month!'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All team members').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Nichitha Kumari'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();

    expect(find.text('Manager'), findsWidgets);
    expect(find.text('2 completed'), findsOneWidget);
    expect(find.text('Completed Tasks: 0'), findsNothing);
    await _reveal(tester, 'Perfect attendance this month!');
    expect(find.text('Rama Devi'), findsNothing);
    expect(find.text('2 days'), findsNothing);
  });

  testWidgets('capital reports rank shared tasks for the capital team', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'id': 7,
              'first_name': 'Meher',
              'last_name': 'Prasad',
              'role': 'employee',
              'is_active': true,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
            {
              'id': 8,
              'first_name': 'Sairam',
              'last_name': 'Potnuru',
              'role': 'manager',
              'is_active': true,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
            {
              'id': 9,
              'first_name': 'Capital',
              'last_name': 'Admin',
              'role': 'admin',
              'is_active': true,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
            {
              'id': 4,
              'first_name': 'Lakshmi',
              'last_name': 'Group',
              'role': 'employee',
              'is_active': true,
              'company_info': {'id': 1, 'name': 'Eswari Group'},
            },
          ],
        },
        'capitalCalls': {'count': 3314, 'results': []},
        'capitalTasks': {
          'count': 2,
          'results': [
            {
              'id': 1,
              'title': 'Office work',
              'status': 'completed',
              'assigned_to': 8,
              'created_at': '2026-08-18T12:00:00Z',
            },
            {
              'id': 2,
              'title': 'Follow up',
              'status': 'in_progress',
              'assigned_to': 7,
              'created_at': '2026-08-18T12:00:00Z',
            },
          ],
        },
        'groupTasks': {
          'results': [
            {
              'id': 11,
              'title': 'Site visit',
              'status': 'completed',
              'assigned_to': 7,
              'company': 1,
              'created_at': '2026-08-18T12:00:00Z',
            },
            {
              'id': 12,
              'title': 'Family visit',
              'status': 'in_progress',
              'assigned_to': 8,
              'company': 1,
              'created_at': '2026-08-18T12:00:00Z',
            },
          ],
        },
        'leaves': {
          'results': [
            {
              'user': 7,
              'status': 'approved',
              'start_date': '${now.year}-$month-12',
              'end_date': '${now.year}-$month-13',
            },
            {
              'user': 4,
              'status': 'approved',
              'start_date': '${now.year}-$month-08',
              'end_date': '${now.year}-$month-08',
            },
            {
              'user': 7,
              'status': 'pending',
              'start_date': '${now.year}-$month-04',
              'end_date': '${now.year}-$month-04',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Reports'), findsOneWidget);
    expect(find.text('1 manager, 1 employee'), findsOneWidget);
    expect(find.text('3314'), findsOneWidget);
    expect(find.text('Total customers'), findsOneWidget);
    expect(find.text('1 completed'), findsOneWidget);
    expect(find.text('All time'), findsOneWidget);
    expect(find.text('Staff Performance Overview'), findsNothing);
    expect(find.text('Add'), findsNothing);
    expect(find.text('Export'), findsNothing);
    expect(find.text('Capital Admin'), findsNothing);
    expect(find.text('Lakshmi Group'), findsNothing);
    await _reveal(tester, 'Completed Tasks: 1');
    expect(find.text('5'), findsOneWidget);
    await _reveal(tester, 'Completed Tasks: 0');
    await _reveal(tester, '2 days');
    expect(find.text('Meher Prasad'), findsWidgets);
    expect(
      find.text('Monthly Leaves – ${monthShort[now.month - 1]} ${now.year}'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ConnectsFilterBar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All team members').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Sairam Potnuru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();

    expect(find.text('3314'), findsOneWidget);
    expect(find.text('Manager'), findsWidgets);
    expect(find.text('0 completed'), findsOneWidget);
    expect(find.text('Completed Tasks: 1'), findsNothing);
    await _reveal(tester, 'Perfect attendance this month!');
    expect(find.text('Meher Prasad'), findsNothing);
    expect(find.text('2 days'), findsNothing);
  });

  testWidgets('capital activity lists the Eswari Capital log', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: const {
        'user': {'first_name': 'Eswari', 'last_name': 'connects'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'id': 7,
              'first_name': 'Meher',
              'last_name': 'Prasad',
              'role': 'employee',
              'is_active': true,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
            {
              'id': 8,
              'first_name': 'Sairam',
              'last_name': 'Potnuru',
              'role': 'manager',
              'is_active': true,
              'company_info': {'id': 3, 'name': 'Eswari Capital'},
            },
          ],
        },
        'capitalActivity': {
          'count': 4,
          'results': [
            {
              'id': 1,
              'user': 7,
              'user_name': 'Meher Prasad',
              'module': 'leaves',
              'action': 'created',
              'details': 'created leave request (casual)',
              'company': 3,
              'created_at': '2026-11-14T10:22:00+05:30',
            },
            {
              'id': 2,
              'user': 7,
              'user_name': 'Meher Prasad',
              'module': 'customers',
              'action': 'updated',
              'details': 'updated a customer',
              'company': 3,
              'created_at': '2026-11-14T09:00:00+05:30',
            },
            {
              'id': 3,
              'user': 8,
              'user_name': 'Sairam Potnuru',
              'module': 'tasks',
              'action': 'created',
              'details': 'created a task',
              'company': 3,
              'created_at': '2026-11-13T09:00:00+05:30',
            },
            {
              'id': 4,
              'user': 4,
              'user_name': 'Other Company',
              'module': 'leads',
              'action': 'deleted',
              'details': 'deleted a group lead',
              'company': 1,
              'created_at': '2026-11-12T09:00:00+05:30',
            },
          ],
        },
      },
    );
    expect(snapshot.capitalActivityRecords, hasLength(3));

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ESWARI CAPITAL'));
    await tester.tap(find.text('ESWARI CAPITAL'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Activity'));
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Eswari Capital — Activity'), findsOneWidget);
    expect(find.text('Showing 3 of 3 activities'), findsOneWidget);
    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Customers (1)'), findsOneWidget);
    expect(find.text('Leaves (1)'), findsOneWidget);
    expect(find.text('Tasks (1)'), findsOneWidget);
    expect(find.text('Leads (0)'), findsOneWidget);
    expect(find.text('Other Company'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('created leave request (casual)'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      filterBar('All users · All modules · All actions'),
    );
    await tester.pumpAndSettle();
    await tester.tap(filterBar('All users · All modules · All actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All users').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Sairam Potnuru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();

    expect(find.text('Showing 1 of 3 activities'), findsOneWidget);
    expect(find.text('Tasks (1)'), findsOneWidget);
    expect(find.text('Leaves (0)'), findsOneWidget);
    expect(find.textContaining('Meher Prasad'), findsNothing);
    expect(find.textContaining('created a task'), findsOneWidget);
  });

  test('unified analytics keeps the website figures', () {
    expect(UnifiedAnalytics.granularity('year'), 'monthly');
    expect(UnifiedAnalytics.granularity('quarter'), 'weekly');
    expect(UnifiedAnalytics.granularity('month'), 'daily');
    expect(UnifiedAnalytics.granularity('today'), 'daily');
    expect(formatInsightAmount(0), '₹0');
    expect(formatInsightAmount(1500), '₹1.5K');
    expect(formatInsightAmount(250000), '₹2.5L');
    expect(formatInsightAmount(10000000), '₹1.0Cr');

    final report = UnifiedAnalytics.fromParts(
      overview: null,
      funnel: null,
      scorecards: null,
      trend: {
        'eswari_lead_trend': [
          {'date': '2026-11-16', 'count': 5},
          {'date': '2026-11-16T20:00:00Z', 'count': 1},
        ],
      },
    );
    expect(report.trend!.leads.first.day, DateTime(2026, 11, 16));
    expect(report.trend!.leads.last.day, DateTime(2026, 11, 16));

    final schedules = InsightSchedule.listFrom([
      {
        'name': 'Weekly Overview',
        'frequency': 'weekly',
        'report_type': 'overview',
        'recipients': ['a@eswari.com', 'b@eswari.com'],
        'is_active': true,
        'last_sent_at': '2026-11-16T02:30:00Z',
      },
      {
        'name': 'Paused Funnel',
        'frequency': 'monthly',
        'report_type': 'funnel',
        'recipients': [],
        'is_active': false,
        'last_sent_at': '2026-11-16',
      },
    ]);
    expect(schedules.first.recipients, 2);
    expect(schedules.first.summary, 'weekly • overview • 2 recipients');
    expect(
      schedules.first.lastSent,
      DateTime.parse('2026-11-16T02:30:00Z').toLocal(),
    );
    expect(schedules.last.lastSent, DateTime(2026, 11, 16));
    expect(schedules.last.active, isFalse);

    final scored = UnifiedScorecard.listFrom({
      'scorecards': [
        {
          'name': 'Lakshmi Ummidi',
          'company_code': 'ESWARI_CAP',
          'company': 'Eswari Capital',
          'role': 'employee',
          'eswari_leads_created': 2,
          'ase_leads_created': 3,
          'capital_customers_created': 4,
          'ase_deals_won': 0,
          'ase_revenue': 0,
          'total_score': 15,
        },
      ],
    });
    expect(scored.single.leads, 9);
    expect(scored.single.company, 'ESWARI_CAP');
    expect(scored.single.roleLabel, 'Employee');
    expect(scored.single.revenue, 0);
  });

  testWidgets('unified analytics shows the cross-company insights', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final periods = <String>[];
    var scheduleLoads = 0;
    final month = _unifiedReport(employees: 41);
    final week = _unifiedReport(employees: 77);

    await tester.pumpWidget(
      AppScope(
        model: AppModel(),
        child: MaterialApp(
          theme: ConnectsTheme.light,
          home: Scaffold(
            body: AdminUnifiedAnalytics(
              load: (period) async {
                periods.add(period);
                return period == 'week' ? week : month;
              },
              loadSchedules: () async {
                scheduleLoads += 1;
                return InsightSchedule.listFrom([
                  {
                    'name': 'Weekly Overview',
                    'frequency': 'weekly',
                    'report_type': 'overview',
                    'recipients': ['a@eswari.com', 'b@eswari.com'],
                    'is_active': true,
                    'last_sent_at': '2026-11-16T20:00:00Z',
                  },
                  {
                    'name': 'Paused Funnel',
                    'frequency': 'monthly',
                    'report_type': 'funnel',
                    'is_active': false,
                    'last_sent_at': '2026-11-16',
                  },
                ]);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(periods, ['month']);
    expect(scheduleLoads, 1);
    expect(find.text('Cross-Company Analytics'), findsOneWidget);
    expect(
      find.text(
        'Unified view across Eswari Group, ASE Technologies & Eswari Capital',
      ),
      findsOneWidget,
    );
    expect(find.text('This Month'), findsOneWidget);
    expect(find.text('₹2.5L'), findsWidgets);
    expect(find.text('4 deals won'), findsOneWidget);
    expect(find.text('₹1.0Cr'), findsOneWidget);
    expect(find.text('2 loans'), findsOneWidget);
    expect(find.text('₹2.2K'), findsWidgets);
    expect(find.text('Proposals + Negotiating'), findsOneWidget);
    expect(find.text('41'), findsOneWidget);
    expect(find.text('3 pending leaves'), findsOneWidget);
    await _reveal(tester, 'Eswari Group (Real Estate)');
    expect(find.text('445'), findsOneWidget);
    expect(find.text('Hot Leads'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    await _reveal(tester, 'ASE Technologies (Marketing)');
    await _reveal(tester, 'Eswari Capital (Finance)');
    expect(find.text('3317'), findsOneWidget);
    expect(find.text('Services Completed'), findsOneWidget);
    await _reveal(tester, 'Revenue & Activity Trend');
    expect(find.text('Eswari Leads'), findsOneWidget);
    expect(find.text('1 Nov · 3'), findsOneWidget);
    expect(find.text('16 Nov · 5'), findsOneWidget);
    expect(find.text('16 Nov · ₹2.5L · 2 deals'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Download'), findsNothing);
    expect(find.text('Template'), findsNothing);
    expect(find.text('New Schedule'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await tester.ensureVisible(find.text('Conversion Funnel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conversion Funnel'));
    await tester.pumpAndSettle();
    expect(
      find.text('ASE Technologies — Lead Conversion Funnel'),
      findsOneWidget,
    );
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('12.5%'), findsOneWidget);
    expect(find.text('N/A'), findsOneWidget);
    expect(find.text('0d'), findsOneWidget);
    expect(find.text('1.5d'), findsOneWidget);
    expect(find.text('8d'), findsOneWidget);
    await _reveal(tester, 'Eswari Capital — Loan Pipeline');
    expect(find.text('Inquiry'), findsOneWidget);
    expect(find.text('₹2.5L'), findsOneWidget);
    await _reveal(tester, 'Eswari Group — Lead Status Distribution');
    expect(find.text('0.9%'), findsOneWidget);

    await tester.ensureVisible(find.text('Employee Scorecards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employee Scorecards'));
    await tester.pumpAndSettle();
    expect(
      find.text('Showing top 2 employees by activity score'),
      findsOneWidget,
    );
    expect(find.text('Lakshmi Ummidi'), findsOneWidget);
    expect(find.text('ESWARI_CAP'), findsOneWidget);
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    await _reveal(tester, 'ASE Technologies');
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('₹1.8K'), findsOneWidget);

    await tester.ensureVisible(find.text('Scheduled Reports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scheduled Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Automated Report Schedules'), findsOneWidget);
    expect(find.text('Weekly Overview'), findsOneWidget);
    expect(find.text('weekly • overview • 2 recipients'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('monthly • funnel • 0 recipients'), findsOneWidget);
    final sentLabel =
        'Last: ${formatFullDate(DateTime.parse('2026-11-16T20:00:00Z').toLocal())}';
    final dayLabel = 'Last: ${formatFullDate(DateTime(2026, 11, 16))}';
    if (sentLabel == dayLabel) {
      expect(find.text(sentLabel), findsNWidgets(2));
    } else {
      expect(find.text(sentLabel), findsOneWidget);
      expect(find.text(dayLabel), findsOneWidget);
    }
    expect(find.text('New Schedule'), findsNothing);
    expect(find.text('Create Schedule'), findsNothing);

    await tester.ensureVisible(find.text('This Month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This Month'));
    await tester.pumpAndSettle();
    expect(find.text('Period'), findsWidgets);
    await tester.tap(find.text('This Week'));
    await tester.pumpAndSettle();

    expect(periods, ['month', 'week']);
    expect(scheduleLoads, 1);
    expect(find.text('This Week'), findsOneWidget);
    await tester.ensureVisible(find.text('Overview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.text('77'), findsOneWidget);
    expect(find.text('41'), findsNothing);
  });

  testWidgets('unified analytics opens from system management', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123')
      ..adminSnapshot = AdminSnapshot.parse(
        login: const {
          'user': {'first_name': 'Eswari', 'last_name': 'connects'},
        },
        feeds: const {},
      );

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SYSTEM MANAGEMENT'));
    await tester.tap(find.text('SYSTEM MANAGEMENT'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Unified Analytics'));
    await tester.tap(find.text('Unified Analytics'));
    await tester.pumpAndSettle();

    expect(find.text('System — Unified Analytics'), findsOneWidget);
    expect(find.text('Cross-Company Analytics'), findsOneWidget);
    expect(find.text('This Month'), findsOneWidget);
    expect(find.text('New Schedule'), findsNothing);
    expect(find.text('Add'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('capital tools match the website emi', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(
        model: AppModel(),
        child: MaterialApp(
          theme: ConnectsTheme.light,
          home: const Scaffold(body: AdminCapitalTools()),
        ),
      ),
    );

    expect(find.text('EMI Calculator'), findsWidgets);
    expect(find.text('₹10,747'), findsOneWidget);
    expect(find.text('₹6,44,817'), findsOneWidget);
    expect(find.text('₹1,44,817'), findsOneWidget);
    expect(find.text('₹5,00,000'), findsOneWidget);
    expect(find.text('10.5% p.a.'), findsOneWidget);
    expect(find.text('60 months (5 years)'), findsOneWidget);
    expect(find.text('28.96%'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Document Checklist'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Document Checklist'), findsOneWidget);
  });
}

UnifiedAnalytics _unifiedReport({required int employees}) {
  return UnifiedAnalytics.fromParts(
    overview: {
      'eswari_group': {
        'leads_total': 445,
        'leads_period': 12,
        'leads_hot': 7,
        'customers_total': 4492,
        'customers_period': 6,
      },
      'ase_technologies': {
        'revenue': 250000,
        'deals_won': 4,
        'pipeline_value': 2200,
        'leads_total': 1386,
        'leads_period': 8,
      },
      'eswari_capital': {
        'loan_value_disbursed': 10000000,
        'loans_disbursed': 2,
        'customers_total': 3317,
        'customers_period': 5,
        'loans_total': 30,
        'services_completed': 6,
      },
      'team': {'total_employees': employees, 'pending_leaves': 3},
    },
    funnel: {
      'ase_technologies': {
        'funnel': {
          'new': {'count': 10},
          'qualified': {'count': 4},
          'won': {'count': 1},
        },
        'conversion_rates': {
          'new_to_qualified': 40,
          'qualified_to_contacted': 10,
          'contacted_to_proposal': 60,
          'proposal_to_won': 0,
          'overall': 12.5,
        },
        'time_in_stage': {
          'new_to_qualified_days': 2,
          'qualified_to_contacted_days': null,
          'contacted_to_proposal_days': 0,
          'proposal_to_won_days': 1.5,
          'total_sales_cycle_days': 8,
        },
      },
      'eswari_capital': {
        'loan_funnel': {
          'inquiry': {'count': 3, 'total_value': 0},
          'disbursed': {'count': 2, 'total_value': 250000},
        },
      },
      'eswari_group': {
        'funnel': {
          'hot': {'count': 7},
          'new': {'count': 13},
        },
        'conversion_rate': 0.9,
      },
    },
    scorecards: {
      'scorecards': [
        {
          'name': 'Lakshmi Ummidi',
          'designation': 'Executive',
          'company_code': 'ESWARI_CAP',
          'company': 'Eswari Capital',
          'role': 'employee',
          'eswari_leads_created': 2,
          'ase_leads_created': 3,
          'capital_customers_created': 4,
          'ase_deals_won': 0,
          'ase_revenue': 0,
          'ase_calls_made': 6,
          'tasks_completed': 1,
          'total_score': 15,
        },
        {
          'name': 'Sairam Potnuru',
          'company': 'ASE Technologies',
          'role': 'manager',
          'ase_deals_won': 2,
          'ase_revenue': 1800,
          'total_score': 4,
        },
      ],
    },
    trend: {
      'eswari_lead_trend': [
        {'date': '2026-11-01', 'count': 3},
        {'date': '2026-11-16', 'count': 5},
      ],
      'ase_revenue_trend': [
        {'date': '2026-11-16', 'revenue': 250000, 'deals': 2},
      ],
    },
  );
}

Future<void> _reveal(WidgetTester tester, String text) async {
  final finder = find.text(text);
  for (var attempt = 0; attempt < 12 && finder.evaluate().isEmpty; attempt++) {
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
  }
  expect(finder, findsOneWidget);
}

Finder filterBar(String label) => find.byWidgetPredicate(
  (widget) => widget is ConnectsFilterBar && widget.label == label,
);

/// Opens the “⋯” menu on the [index]th card so its actions can be found by tooltip.
Future<void> openActions(WidgetTester tester, [int? index]) async {
  final menus = find.byTooltip('More actions');
  final menu = index == null ? menus.first : menus.at(index);
  await tester.ensureVisible(menu);
  await tester.pumpAndSettle();
  await tester.tap(menu);
  await tester.pumpAndSettle();
}

/// Closes an open “⋯” menu without choosing anything.
Future<void> closeActions(WidgetTester tester) async {
  await tester.tapAt(const Offset(4, 4));
  await tester.pumpAndSettle();
}
