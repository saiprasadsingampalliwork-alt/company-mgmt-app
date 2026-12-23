import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eswari_connects/app.dart';
import 'package:eswari_connects/models/admin_snapshot.dart';
import 'package:eswari_connects/state/app_model.dart';
import 'package:eswari_connects/widgets/connects_button.dart';

void main() {
  testWidgets('signing in keeps the logo in the center', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final model = AppModel()..restoring = true;
    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));

    expect(find.text('Signing you in'), findsOneWidget);
    final logo = tester.getRect(find.text('CONNECTS'));
    expect(logo.center.dx, closeTo(195, 12));
  });

  testWidgets('signs in, opens holidays, and toggles dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(model: AppModel(), child: const ConnectsApp()),
    );
    expect(find.text('Staff / Manager'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);

    await tester.tap(find.text('Staff / Manager'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'staff');
    await tester.enterText(find.byType(TextField).last, 'welcome123');

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('CONNECTS Dashboard'), findsOneWidget);
    expect(find.text('48'), findsOneWidget);
    expect(find.text('5 new announcements'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('ASE TECHNOLOGIES'), findsNothing);
    await tester.tap(find.text('Holidays'));
    await tester.pumpAndSettle();
    expect(find.text('Company Holidays'), findsOneWidget);
    expect(find.text('Holiday Types'), findsOneWidget);
    expect(find.text('National'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
    await tester.tap(find.byKey(const Key('dark-mode')));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Company Holidays'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('leave request stays disabled until the form is valid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(model: AppModel(), child: const ConnectsApp()),
    );
    await tester.tap(find.text('Staff / Manager'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'staff');
    await tester.enterText(find.byType(TextField).last, 'welcome123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leaves'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply leave'));
    await tester.pumpAndSettle();

    expect(find.text('Apply for Leave'), findsOneWidget);
    final submit = tester.widget<ConnectsButton>(
      find.widgetWithText(ConnectsButton, 'Submit Request'),
    );
    expect(submit.onPressed, isNull);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('My Leaves'), findsOneWidget);
  });

  testWidgets('admin signs in to a separate sidebar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(model: AppModel(), child: const ConnectsApp()),
    );
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Admin sign in'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .controller
          .text,
      '',
    );
    expect(find.text('Staff / Manager'), findsNothing);

    final model = AppModel()
      ..signIn(admin: true, userId: 'eswari_admin', password: 'admin123');
    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Home'), findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Eswari connects'), findsOneWidget);
    expect(find.text('COMMON'), findsOneWidget);
    expect(find.text('ASE TECHNOLOGIES'), findsOneWidget);
    expect(find.text('ESWARI GROUP'), findsOneWidget);
    expect(find.text('ESWARI CAPITAL'), findsOneWidget);
    expect(find.text('SYSTEM MANAGEMENT'), findsOneWidget);
    expect(find.text('Activity Logs'), findsNothing);

    await tester.tap(find.text('COMMON'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Birthday Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Screen reference needed'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ASE TECHNOLOGIES'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Calls'));
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();
    expect(find.text('ASE Calls'), findsOneWidget);
  });

  testWidgets('ase employee screens use his GET feeds', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {'id': 7, 'first_name': 'Sai', 'last_name': 'Prasad'},
        'company': {'id': 2, 'name': 'ASE Technologies', 'code': 'ASE'},
      },
      feeds: {
        'aseCalls': {
          'count': 2,
          'results': [
            {'id': 1, 'name': 'Other person', 'assigned_to': 4},
            {
              'id': 2,
              'name': 'Mine',
              'assigned_to': 7,
              'call_status': 'answered',
            },
          ],
        },
        'aseStats': {
          'total': 2,
          'converted': 0,
          'pending_calls': 1,
          'by_call_status': {
            'answered': {'count': 1, 'label': 'Answered'},
          },
        },
        'aseLeadStats': {'total': 1, 'by_status': {}},
        'aseLeads': {
          'count': 1,
          'results': [
            {
              'id': 8,
              'company_name': 'Sai Lead',
              'contact_person': 'Sai',
              'phone': '9000000007',
              'status': 'new',
              'created_by': 7,
            },
          ],
        },
        'holidays': {
          'results': [
            {
              'id': 4,
              'name': 'Working Day',
              'start_date': '2026-11-26',
              'end_date': '2026-11-26',
              'holiday_type': 'company',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: false, userId: 'ase_employee', password: 'x')
      ..staffSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(RegExp(r'^Good (morning|afternoon|evening), Sai$')),
      findsOneWidget,
    );
    expect(find.text('My ASE Leads'), findsOneWidget);
    expect(find.text('Leave Statistics'), findsOneWidget);
    expect(find.text('Quick Settings'), findsNothing);
    expect(find.text('New Announcements'), findsNothing);
    expect(find.text('Mine'), findsNothing);
    expect(find.text('48'), findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Employees'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Dashboard'),
      ),
      findsOneWidget,
    );
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Announcements'), findsNothing);
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('Holidays')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Holidays')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Working Day'), findsWidgets);
    expect(find.byTooltip('Add holiday'), findsNothing);
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('Settings')),
      findsNothing,
    );
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Compact View'), findsNothing);
    expect(find.text('Auto Refresh'), findsNothing);

    await tester.tap(find.text('Calls').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('Other person'), findsNothing);
    expect(find.byTooltip('Add call'), findsOneWidget);
    expect(find.byTooltip('Import calls'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to lead'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);

    await tester.tap(find.byTooltip('Add call'));
    await tester.pumpAndSettle();
    expect(find.text('Add call'), findsWidgets);
    expect(find.text('Phone Number'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await openActions(tester);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit call'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Leads')),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Add lead'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to task'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);
    expect(find.text('Sai Lead'), findsOneWidget);

    await tester.tap(find.byTooltip('Add lead'));
    await tester.pumpAndSettle();
    expect(find.text('Add lead'), findsWidgets);
    expect(find.text('Company Name'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Tasks')),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Add task'), findsNothing);
    expect(find.byTooltip('Import tasks'), findsNothing);
    expect(find.byTooltip('Edit'), findsNothing);
  });

  testWidgets('eswari group manager screens use her GET feeds', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'first_name': 'Shivani',
          'last_name': 'Sangaru',
          'role': 'manager',
        },
        'company': {'id': 1, 'name': 'Eswari Group', 'code': 'ESWARI'},
      },
      feeds: {
        'groupCalls': {
          'count': 1511,
          'results': [
            {'id': 12, 'name': 'Ravi Site Visit', 'call_status': 'pending'},
          ],
        },
        'groupLeads': {
          'count': 149,
          'results': [
            {'id': 21, 'name': 'Meadows Enquiry', 'status': 'hot'},
          ],
        },
        'hotLeads': {'count': 9, 'results': []},
        'groupTasks': {
          'count': 15,
          'results': [
            {
              'id': 18,
              'title': 'Family visit follow-up',
              'status': 'family_visit',
            },
          ],
        },
        'projects': {
          'count': 17,
          'results': [
            {'id': 4, 'name': 'Harbour Residency', 'status': 'completed'},
          ],
        },
        'leaves': {
          'count': 4,
          'results': [
            {'leave_type': 'sick', 'status': 'approved'},
          ],
        },
        'activity': {
          'count': 201,
          'results': [
            {
              'user_name': 'Shivani Sangaru',
              'module': 'leads',
              'action': 'deleted',
              'details': 'deleted lead: Unknown Lead',
            },
          ],
        },
        'announcements': {'count': 5, 'results': []},
      },
    );
    final model = AppModel()
      ..signIn(admin: false, userId: 'group_manager', password: 'x')
      ..staffSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('149'), findsOneWidget);
    expect(find.text('Created by team'), findsOneWidget);
    expect(find.text('0 active'), findsOneWidget);
    expect(find.text('1511'), findsNothing);
    expect(model.roleLabel, 'Manager · Eswari Group');

    await tester.scrollUntilVisible(
      find.text('Team Calendar'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Reminders'), findsWidgets);
    expect(find.text('No reminders set'), findsOneWidget);
    expect(find.text('Team Calendar'), findsOneWidget);
    expect(find.text('Select a date'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('No employees are assigned to your team.'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hot'), findsOneWidget);
    expect(find.text('Family Visit'), findsOneWidget);
    expect(
      find.text('No employees are assigned to your team.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ravi Site Visit'), findsOneWidget);
    expect(find.text('Showing 1 of 1511'), findsOneWidget);
    expect(find.byTooltip('Add call'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to lead'), findsOneWidget);
    await closeActions(tester);

    await openActions(tester);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit call'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await openActions(tester);
    await tester.tap(find.byTooltip('Convert to lead'));
    await tester.pumpAndSettle();
    expect(find.text('Convert to lead'), findsWidgets);
    expect(find.text('Requirement'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add call'));
    await tester.pumpAndSettle();
    expect(find.text('Add call'), findsWidgets);
    expect(find.textContaining('Name'), findsWidgets);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Assign to Employee'), findsOneWidget);
    expect(find.text('Scheduled Call Date (Optional)'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    final leads = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Leads'),
    );
    await tester.ensureVisible(leads);
    await tester.tap(leads);
    await tester.pumpAndSettle();
    expect(find.textContaining('Meadows Enquiry'), findsOneWidget);
    expect(find.byTooltip('Add lead'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.byTooltip('Convert to task'), findsOneWidget);
    await closeActions(tester);

    await openActions(tester);
    await tester.tap(find.byTooltip('Convert to task'));
    await tester.pumpAndSettle();
    expect(find.text('Convert to task'), findsWidgets);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Assigned to'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add lead'));
    await tester.pumpAndSettle();
    expect(find.text('Add lead'), findsWidgets);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Lead Source'), findsOneWidget);
    expect(find.text('Assigned Projects'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await openActions(tester);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit lead'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    final tasks = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Tasks'),
    );
    await tester.ensureVisible(tasks);
    await tester.tap(tasks);
    await tester.pumpAndSettle();
    expect(find.textContaining('Family visit follow-up'), findsOneWidget);
    expect(find.byTooltip('Add task'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);

    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('Add task'), findsWidgets);
    expect(find.text('Title'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await openActions(tester);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    final projects = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Projects'),
    );
    await tester.ensureVisible(projects);
    await tester.tap(projects);
    await tester.pumpAndSettle();
    expect(find.text('Harbour Residency'), findsOneWidget);
    expect(find.byTooltip('Add project'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);

    await tester.tap(find.byTooltip('Add project'));
    await tester.pumpAndSettle();
    expect(find.text('Add project'), findsWidgets);
    expect(find.text('Cover image'), findsOneWidget);
    expect(find.text('Blueprint image'), findsOneWidget);
    expect(find.text('Upload file'), findsWidgets);
    expect(find.text('Project name'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Property type'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await openActions(tester);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit project'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Employees'), findsOneWidget);
    expect(find.text('Conversion Analytics'), findsOneWidget);
    final activity = find.text('Activity');
    await tester.ensureVisible(activity.last);
    await tester.tap(activity.last);
    await tester.pumpAndSettle();
    expect(find.textContaining('deleted lead: Unknown Lead'), findsOneWidget);
  });

  testWidgets('eswari group employee can add, edit, and convert calls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'id': 5,
          'first_name': 'Ravi',
          'last_name': 'Kumar',
          'role': 'employee',
        },
        'company': {'id': 1, 'name': 'Eswari Group', 'code': 'ESWARI'},
      },
      feeds: {
        'groupCalls': {
          'count': 1,
          'results': [
            {
              'id': 3,
              'name': 'Site enquiry',
              'phone': '9000000001',
              'call_status': 'pending',
              'assigned_to': 5,
            },
          ],
        },
        'groupLeads': {
          'count': 1,
          'results': [
            {
              'id': 9,
              'name': 'Plot enquiry',
              'phone': '9000000002',
              'status': 'new',
              'assigned_to': 5,
              'company': 1,
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: false, userId: 'group_employee', password: 'x')
      ..staffSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calls').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Site enquiry'), findsOneWidget);
    expect(find.byTooltip('Add call'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to lead'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);

    await openActions(tester);
    await tester.tap(find.byTooltip('Convert to lead'));
    await tester.pumpAndSettle();
    expect(find.text('Convert to lead'), findsWidgets);
    expect(find.text('Requirement'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Leads')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plot enquiry'), findsOneWidget);
    expect(find.byTooltip('Add lead'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to task'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);

    await openActions(tester);
    await tester.tap(find.byTooltip('Convert to task'));
    await tester.pumpAndSettle();
    expect(find.text('Convert to task'), findsWidgets);
    expect(find.text('Title'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
  });

  testWidgets('capital staff see capital screens without employees', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'id': 9,
          'first_name': 'Lata',
          'last_name': 'Rao',
          'role': 'employee',
        },
        'company': {'id': 3, 'name': 'Eswari Capital', 'code': 'ESWARI_CAP'},
      },
      feeds: {
        'loans': {
          'count': 2,
          'results': [
            {'id': 1, 'applicant_name': 'Other loan', 'assigned_to': 4},
            {'id': 2, 'applicant_name': 'Lata loan', 'assigned_to': 9},
          ],
        },
        'capitalCalls': {
          'count': 1,
          'results': [
            {
              'id': 3,
              'name': 'Lata call',
              'phone': '9000000009',
              'assigned_to': 9,
              'call_status': 'pending',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: false, userId: 'capital_staff', password: 'x')
      ..staffSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(RegExp(r'^Good (morning|afternoon|evening), Lata$')),
      findsOneWidget,
    );
    expect(find.text('My Loans'), findsOneWidget);
    expect(find.text('Lata loan'), findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Employees'), findsNothing);
    expect(find.text('Loans'), findsWidgets);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Calls'), findsWidgets);
    expect(find.text('Leads'), findsNothing);
    await tester.tap(find.text('Calls').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('Lata call'), findsOneWidget);
    expect(find.byTooltip('Add call'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Convert to lead'), findsNothing);
    await closeActions(tester);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('Lata loan'), findsOneWidget);
    expect(find.text('Other loan'), findsNothing);
  });

  testWidgets('capital manager sees only capital employees', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'id': 4,
          'first_name': 'Meera',
          'last_name': 'Rao',
          'role': 'manager',
        },
        'company': {'id': 3, 'name': 'Eswari Capital', 'code': 'ESWARI_CAP'},
      },
      feeds: {
        'users': {
          'results': [
            {
              'id': 9,
              'first_name': 'Lata',
              'last_name': 'Rao',
              'role': 'employee',
              'company': 3,
            },
            {
              'id': 8,
              'first_name': 'Group',
              'last_name': 'Person',
              'role': 'employee',
              'company': 1,
              'company_info': {'id': 1, 'name': 'Eswari Group'},
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: false, userId: 'capital_manager', password: 'x')
      ..staffSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();

    expect(find.text('Lata Rao'), findsOneWidget);
    expect(find.text('Group Person'), findsNothing);

    await tester.tap(find.text('All Roles'));
    await tester.pumpAndSettle();
    expect(find.text('Admin'), findsNothing);
    expect(find.text('HR'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Employee'), findsWidgets);
  });

  testWidgets('staff apply and edit their own leave only', (tester) async {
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

    final snapshot = AdminSnapshot.parse(
      login: {
        'user': {
          'id': 9,
          'first_name': 'Lata',
          'last_name': 'Rao',
          'role': 'employee',
        },
        'company': {'id': 3, 'name': 'Eswari Capital', 'code': 'ESWARI_CAP'},
      },
      feeds: {
        'leaves': {
          'results': [
            {
              'id': 2,
              'user': 9,
              'user_name': 'Lata Rao',
              'leave_type': 'casual',
              'start_date': iso(today),
              'end_date': iso(today),
              'reason': 'Family function',
              'status': 'pending',
            },
            {
              'id': 3,
              'user': 9,
              'user_name': 'Lata Rao',
              'leave_type': 'sick',
              'start_date': iso(today),
              'end_date': iso(today),
              'reason': 'Already approved',
              'status': 'approved',
            },
            {
              'id': 4,
              'user': 4,
              'user_name': 'Other Person',
              'leave_type': 'annual',
              'start_date': iso(today),
              'end_date': iso(today),
              'reason': 'Someone else',
              'status': 'pending',
            },
          ],
        },
      },
    );
    final model = AppModel()
      ..signIn(admin: false, userId: 'capital_staff', password: 'x')
      ..staffSnapshot = snapshot;

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    final leaves = find.text('Leaves');
    await tester.ensureVisible(leaves.last);
    await tester.tap(leaves.last);
    await tester.pumpAndSettle();

    expect(find.text('Leaves'), findsWidgets);
    expect(find.text('Family function'), findsOneWidget);
    expect(find.text('Other Person'), findsNothing);
    expect(find.byTooltip('Apply leave'), findsOneWidget);
    await openActions(tester);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsNothing);
    await closeActions(tester);
    expect(find.byTooltip('Approve'), findsNothing);
    expect(find.byTooltip('Reject'), findsNothing);

    await tester.tap(find.byTooltip('Apply leave'));
    await tester.pumpAndSettle();
    expect(find.text('Apply leave'), findsWidgets);
    expect(find.text('Employee'), findsNothing);
    expect(find.text('Status'), findsNothing);
  });
}

/// Opens the “⋯” menu on the first card so its actions can be found by tooltip.
Future<void> openActions(WidgetTester tester) async {
  final menu = find.byTooltip('More actions').first;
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
