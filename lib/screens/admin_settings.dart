import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';

/// Account, notifications, appearance, and sign-out on one page.
///
/// Profile edits, a password change, and a system reset all write to the
/// account. This screen shows the saved profile and the preferences that
/// already apply on this device.
class AdminSettings extends StatelessWidget {
  const AdminSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final data = model.adminSnapshot;
    if (data == null) return const SizedBox.shrink();
    return ConnectsPage(
      children: [
        _Profile(data: data),
        const _Notifications(),
        const _Appearance(),
        const _SignOut(),
      ],
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.data});

  final AdminSnapshot data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = '${data.firstName} ${data.lastName}'.trim();
    final shown = name.isEmpty ? 'Admin' : name;
    final role = data.accountRole.isEmpty ? 'Admin' : data.accountRole;
    final phone = _phone(data);
    return ConnectsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading(icon: Icons.person_outline, title: 'Profile'),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initial(shown),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shown,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConnectsStatusChip(label: role, color: colors.primary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Field(label: 'First name', value: data.firstName),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Field(label: 'Last name', value: data.lastName),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Field(
            label: 'Email',
            value: data.email,
            icon: Icons.mail_outline,
          ),
          const SizedBox(height: 8),
          _Field(
            label: 'Phone',
            value: phone,
            icon: Icons.phone_outlined,
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: colors.textMuted),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.isEmpty ? 'Not set' : value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notifications extends StatelessWidget {
  const _Notifications();

  static const _topics = [
    (Icons.event_available_outlined, 'Leave request approvals and rejections'),
    (Icons.campaign_outlined, 'New announcements'),
    (Icons.task_alt_outlined, 'Task assignments and updates'),
    (Icons.folder_outlined, 'Project updates'),
    (Icons.people_outline, 'New leads and customer updates'),
    (Icons.notification_important_outlined, 'Important system alerts'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Updates sent for this account',
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < _topics.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.raised,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    Icon(_topics[index].$1, size: 18, color: colors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _topics[index].$2,
                        style: const TextStyle(fontSize: 13, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Appearance extends StatelessWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    return ConnectsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading(icon: Icons.palette_outlined, title: 'Appearance'),
          const SizedBox(height: 12),
          _Toggle(
            icon: Icons.dark_mode_outlined,
            title: 'Dark mode',
            subtitle: 'Switch between light and dark theme',
            value: model.darkMode,
            onChanged: model.setDarkMode,
            toggleKey: const Key('admin-dark-mode'),
          ),
          const SizedBox(height: 8),
          _Toggle(
            icon: Icons.view_compact_outlined,
            title: 'Compact view',
            subtitle: 'Reduce spacing for more content',
            value: model.compactView,
            onChanged: model.setCompactView,
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.toggleKey,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key? toggleKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            ConnectsSwitch(
              key: toggleKey,
              value: value,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _SignOut extends StatelessWidget {
  const _SignOut();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    return ConnectsCard(
      padding: const EdgeInsets.all(16),
      color: colors.soften(colors.danger, 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ConnectsSoftIcon(
                icon: Icons.logout,
                color: colors.danger,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sign out',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Sign out of your account on this device',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConnectsButton(
            label: 'Sign out',
            icon: Icons.logout,
            primary: false,
            foreground: colors.danger,
            onPressed: model.signOut,
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        ConnectsSoftIcon(icon: icon, color: colors.primary, size: 36),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String _phone(AdminSnapshot data) {
  if (data.phone.isNotEmpty) return data.phone;
  final email = data.email.toLowerCase();
  if (email.isEmpty) return '';
  for (final person in data.users) {
    if (person.email.toLowerCase() == email && person.phone.isNotEmpty) {
      return person.phone;
    }
  }
  return '';
}

String _initial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed[0].toUpperCase();
}
