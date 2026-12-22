import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eswari_connects/app.dart';
import 'package:eswari_connects/models/models.dart';
import 'package:eswari_connects/screens/shell_screen.dart';
import 'package:eswari_connects/state/app_model.dart';

void main() {
  const sizes = <Size>[
    Size(320, 568),
    Size(360, 640),
    Size(390, 844),
    Size(412, 915),
    Size(480, 800),
    Size(844, 390),
    Size(667, 375),
    Size(280, 640),
  ];

  for (final size in sizes) {
    testWidgets('no overflow at ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      final logs = <String>[];
      var where = 'startup';
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        final dump = details.toString();
        if (dump.contains('overflowed')) {
          final lines = dump
              .split('\n')
              .where(
                (line) => line.contains('overflowed') || line.contains('/lib/'),
              )
              .take(4)
              .join(' ');
          logs.add('$where: $lines');
        }
        previous?.call(details);
      };
      addTearDown(() => FlutterError.onError = previous);

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final errors = <String>[];

      await tester.pumpWidget(
        AppScope(model: AppModel(), child: const ConnectsApp()),
      );
      await _settle(tester, errors, () => where = 'login');

      await tester.ensureVisible(find.text('Admin'));
      await tester.tap(find.text('Admin'));
      await _settle(tester, errors, () => where = 'admin login');
      await tester.tap(find.byTooltip('Back'));
      await _settle(tester, errors, () => where = 'portal');

      final loginModel = AppScope.of(
        tester.element(find.text('Staff / Manager')),
      );
      loginModel.signIn(admin: false, userId: 'staff', password: 'welcome123');
      await _settle(tester, errors, () => where = 'dashboard');

      final model = AppScope.of(tester.element(find.byType(ShellScreen)));
      for (final section in AppSection.values) {
        model.go(section);
        await _settle(tester, errors, () => where = section.menuLabel);
      }

      model.go(AppSection.tasks);
      await _settle(tester, errors, () => where = 'tasks again');
      await tester.tap(find.text('Add Task'));
      await _settle(tester, errors, () => where = 'add task');
      await tester.tap(find.byTooltip('Close'));
      await _settle(tester, errors, () => where = 'close task sheet');

      model.go(AppSection.projects);
      model.showProject(model.projects.first.id);
      await _settle(tester, errors, () => where = 'project detail');

      await tester.tap(find.byTooltip('Open menu'));
      await _settle(tester, errors, () => where = 'drawer');
      if (find.byTooltip('Sign out').evaluate().isNotEmpty) {
        await tester.tap(find.byTooltip('Sign out'));
        await _settle(tester, errors, () => where = 'signed out');
      } else {
        model.signOut();
        await _settle(tester, errors, () => where = 'signed out');
      }

      final adminModel = AppScope.of(tester.element(find.text('Admin')));
      adminModel.signIn(
        admin: true,
        userId: 'eswari_admin',
        password: 'admin123',
      );
      await _settle(tester, errors, () => where = 'admin dashboard');

      await tester.tap(find.byTooltip('Open menu'));
      await _settle(tester, errors, () => where = 'admin drawer');
      final drawerList = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      );
      for (final label in [
        'COMMON',
        'ASE TECHNOLOGIES',
        'ESWARI GROUP',
        'ESWARI CAPITAL',
        'SYSTEM MANAGEMENT',
      ]) {
        await tester.scrollUntilVisible(
          find.text(label),
          80,
          scrollable: drawerList,
        );
        await tester.tap(find.text(label));
        await _settle(tester, errors, () => where = label);
      }

      expect(logs, isEmpty, reason: logs.join('\n'));
      expect(errors, isEmpty, reason: errors.join('\n'));
    });
  }
}

Future<void> _settle(
  WidgetTester tester,
  List<String> errors,
  void Function() mark,
) async {
  mark();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  Object? exception;
  while ((exception = tester.takeException()) != null) {
    final text = exception.toString();
    if (!text.contains('overflowed') && !text.contains('Multiple exceptions')) {
      errors.add(text);
    }
  }
}
