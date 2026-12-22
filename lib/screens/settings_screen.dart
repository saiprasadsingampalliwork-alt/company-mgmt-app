import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  var _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    final model = AppScope.of(context);
    _first.text = model.firstName;
    _last.text = model.lastName;
    _seeded = true;
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    return ConnectsPage(
      children: [
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Push Notifications',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                'Receive real-time notifications',
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      model.notificationsEnabled
                          ? 'Notifications enabled'
                          : 'Notifications disabled',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  ConnectsButton(
                    label: model.notificationsEnabled ? 'Disable' : 'Enable',
                    icon: Icons.notifications_outlined,
                    expand: false,
                    onPressed: () =>
                        model.setNotifications(!model.notificationsEnabled),
                  ),
                ],
              ),
            ],
          ),
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile Information',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              ConnectsTextField(label: 'First Name', controller: _first),
              const SizedBox(height: 10),
              ConnectsTextField(label: 'Last Name', controller: _last),
              const SizedBox(height: 12),
              ConnectsButton(
                label: 'Update Profile',
                icon: Icons.save_outlined,
                onPressed: () {
                  if (_first.text.trim().isEmpty || _last.text.trim().isEmpty) {
                    showConnectsMessage(
                      context,
                      'Enter both first and last name.',
                    );
                    return;
                  }
                  model.updateProfile(first: _first.text, last: _last.text);
                  showConnectsMessage(context, 'Profile updated');
                },
              ),
            ],
          ),
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Appearance & Behavior',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              _SettingRow(
                label: 'Dark Mode',
                trailing: ConnectsSwitch(
                  key: const Key('dark-mode'),
                  value: model.darkMode,
                  onChanged: model.setDarkMode,
                ),
              ),
              _SettingRow(
                label: 'Compact View',
                trailing: ConnectsSwitch(
                  value: model.compactView,
                  onChanged: model.setCompactView,
                ),
              ),
              _SettingRow(
                label: 'Auto Refresh',
                trailing: ConnectsSelectField(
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
              ),
            ],
          ),
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Security',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              ConnectsButton(
                label: 'Change Password',
                icon: Icons.lock_outline,
                primary: false,
                onPressed: () =>
                    showConnectsSheet(context, const _PasswordForm()),
              ),
              const SizedBox(height: 8),
              ConnectsButton(
                label: 'Sign Out',
                icon: Icons.logout,
                primary: false,
                foreground: colors.danger,
                onPressed: model.signOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.trailing});

  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
          const SizedBox(width: 12),
          Flexible(child: trailing),
        ],
      ),
    );
  }
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm();

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _obscure = true;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _valid {
    return _current.text.isNotEmpty &&
        _next.text.length >= 6 &&
        _next.text == _confirm.text;
  }

  void _save() {
    final model = AppScope.of(context);
    if (_current.text != model.password) {
      setState(() => _error = 'Current password does not match.');
      return;
    }
    if (_next.text == _current.text) {
      setState(() => _error = 'Choose a different password.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    model.changePassword(_next.text);
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Password updated')));
  }

  @override
  Widget build(BuildContext context) {
    return ConnectsSheetFrame(
      title: 'Change Password',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Cancel',
              primary: false,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Update Password',
              onPressed: _valid ? _save : null,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsTextField(
            label: 'Current Password',
            controller: _current,
            obscure: _obscure,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'New Password',
            controller: _next,
            obscure: _obscure,
            helper: 'At least 6 characters',
            onChanged: (_) => setState(() => _error = null),
            suffix: IconButton(
              tooltip: _obscure ? 'Show passwords' : 'Hide passwords',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Confirm Password',
            controller: _confirm,
            obscure: _obscure,
            error:
                _error ??
                (_confirm.text.isNotEmpty && _confirm.text != _next.text
                    ? 'Passwords do not match'
                    : null),
            onChanged: (_) => setState(() => _error = null),
          ),
        ],
      ),
    );
  }
}
