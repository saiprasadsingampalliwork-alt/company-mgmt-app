import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/admin_shell_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/shell_screen.dart';
import 'state/app_model.dart';
import 'theme/connects_theme.dart';
import 'widgets/connects_logo.dart';

class ConnectsApp extends StatelessWidget {
  const ConnectsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final dark = model.darkMode;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: MaterialApp(
        title: 'CONNECTS',
        debugShowCheckedModeBanner: false,
        theme: ConnectsTheme.light,
        darkTheme: ConnectsTheme.dark,
        themeMode: model.themeMode,
        scrollBehavior: const _AppScrollBehavior(),
        builder: (context, child) {
          return ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
        home: model.restoring
            ? const _SessionGate()
            : model.sessionHeld && !model.loggedIn
            ? _SessionGate(
                message: model.restoreError ?? 'Could not reach eswariconnects.com. Check the connection and try again.',
              )
            : !model.loggedIn
            ? const AuthScreen()
            : model.isAdmin
            ? const AdminShellScreen()
            : const ShellScreen(),
      ),
    );
  }
}

class _SessionGate extends StatelessWidget {
  const _SessionGate({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final busy = message == null;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ConnectsLogo(size: 48),
                const SizedBox(height: 16),
                Text(
                  'CONNECTS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.6,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                if (busy) ...[
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Signing you in',
                    style: TextStyle(fontSize: 14, color: colors.textSecondary),
                  ),
                ] else ...[
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConnectsButton(
                    label: 'Try again',
                    icon: Icons.refresh,
                    onPressed: model.restore,
                  ),
                  TextButton(
                    onPressed: model.signOut,
                    child: const Text('Sign out'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
