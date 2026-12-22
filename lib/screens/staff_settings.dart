import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

/// Preferences for an employee account. These stay on this device.
class StaffSettings extends StatelessWidget {
  const StaffSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    return ConnectsPage(
      children: [
        ConnectsCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Toggle(
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                subtitle: 'Switch between light and dark theme',
                value: model.darkMode,
                onChanged: model.setDarkMode,
              ),
              const SizedBox(height: 8),
              _Toggle(
                icon: Icons.notifications_none_outlined,
                title: 'Notifications',
                subtitle: 'Alerts for this account on this device',
                value: model.notificationsEnabled,
                onChanged: model.setNotifications,
              ),
              const SizedBox(height: 8),
              _Toggle(
                icon: Icons.view_compact_outlined,
                title: 'Compact View',
                subtitle: 'Reduce spacing for more content',
                value: model.compactView,
                onChanged: model.setCompactView,
              ),
            ],
          ),
        ),
        ConnectsCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.refresh, size: 18, color: colors.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Auto Refresh',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'How often lists reload while you stay on a screen',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 12),
              ConnectsSelectField(
                value: autoRefreshLabel(model.autoRefreshSeconds),
                options: [
                  for (final seconds in kAutoRefreshOptions)
                    autoRefreshLabel(seconds),
                ],
                onChanged: (value) {
                  final match = kAutoRefreshOptions.firstWhere(
                    (seconds) => autoRefreshLabel(seconds) == value,
                  );
                  model.setAutoRefresh(match);
                },
              ),
            ],
          ),
        ),
      ],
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
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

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
            ConnectsSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
