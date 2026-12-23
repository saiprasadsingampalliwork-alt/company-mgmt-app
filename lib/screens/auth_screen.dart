import 'package:flutter/material.dart';

import '../theme/connects_theme.dart';
import '../widgets/connects_logo.dart';
import 'login_screen.dart';

/// Chooses the staff sign-in or the admin sign-in. The two forms stay separate.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool? _admin;

  @override
  Widget build(BuildContext context) {
    final admin = _admin;
    if (admin == null) {
      return _PortalScreen(
        onStaff: () => setState(() => _admin = false),
        onAdmin: () => setState(() => _admin = true),
      );
    }
    return LoginScreen(
      key: ValueKey(admin),
      admin: admin,
      onBack: () => setState(() => _admin = null),
      onSwitch: () => setState(() => _admin = !admin),
    );
  }
}

class _PortalScreen extends StatelessWidget {
  const _PortalScreen({required this.onStaff, required this.onAdmin});

  final VoidCallback onStaff;
  final VoidCallback onAdmin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    final short = MediaQuery.sizeOf(context).height < 700;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, short ? 8 : 28, 20, 16),
          children: [
            SizedBox(height: short ? 0 : 8),
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  border: light ? null : Border.all(color: colors.border),
                  boxShadow: light
                      ? const [
                          BoxShadow(
                            color: Color(0x1414281E),
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: ConnectsLogo(size: 36),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'CONNECTS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.6,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.6,
                height: 1.15,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose the account you use for this app.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
            SizedBox(height: short ? 12 : 22),
            _PortalCard(
              icon: Icons.badge_outlined,
              title: 'Staff / Manager',
              subtitle:
                  'Your branch dashboard for calls, leads, tasks, and leaves.',
              onTap: onStaff,
            ),
            const SizedBox(height: 12),
            _PortalCard(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Admin',
              subtitle: 'ASE Technologies, Eswari Group, Eswari Capital, and system setup.',
              onTap: onAdmin,
            ),
          ],
        ),
      ),
    );
  }
}

class _PortalCard extends StatelessWidget {
  const _PortalCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Row(
          children: [
            ConnectsSoftIcon(icon: icon, color: colors.primary, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConnectsIcon(Icons.chevron_right, color: colors.textMuted),
          ],
        ),
      ),
    );
  }
}
