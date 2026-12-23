import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import 'admin_editor.dart';

/// Create or edit an announcement. Fields match the saved announcement record.
Future<void> showAnnouncementForm(
  BuildContext context, {
  AdminCard? item,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => _AnnouncementForm(item: item),
  );
}

class _AnnouncementForm extends StatefulWidget {
  const _AnnouncementForm({this.item});

  final AdminCard? item;

  @override
  State<_AnnouncementForm> createState() => _AnnouncementFormState();
}

class _AnnouncementFormState extends State<_AnnouncementForm> {
  late final TextEditingController _title;
  late final TextEditingController _message;
  late String _priority;
  late bool _active;
  late Set<String> _roles;
  late Set<int> _companies;
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _title = TextEditingController(text: item?.title ?? '');
    _message = TextEditingController(text: item?.detail ?? '');
    _priority = _priorityValue(item?.status ?? '');
    _active = item?.active ?? true;
    _roles = {
      for (final role in item?.roles ?? const <String>[]) role.toLowerCase(),
    };
    _companies = {...?item?.companyIds};
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final message = _message.text.trim();
    if (title.isEmpty || message.isEmpty) {
      setState(() => _error = 'Title and message are required.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = <String, dynamic>{
      'title': title,
      'message': message,
      'priority': _priority,
      'is_active': _active,
      'target_roles': _roles.toList(),
      if (_companies.isNotEmpty) 'companies': _companies.toList(),
    };
    final id = widget.item?.id;
    final error = await runWithAdminBusy(
      context,
      () => AppScope.of(context).writeAdmin(
        method: id == null ? 'POST' : 'PATCH',
        path: id == null ? '/announcements/' : '/announcements/$id/',
        body: body,
      ),
    );
    if (!mounted) return;
    if (error == null || error == savedNeedsRefreshMessage) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.pop(context);
      if (error != null) {
        messenger?.showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final companies = AppScope.of(context).adminSnapshot?.companies ?? const [];
    final editing = widget.item != null;
    final height = MediaQuery.sizeOf(context).height * 0.92;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: SizedBox(
          height: height,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      editing ? 'Edit announcement' : 'Create announcement',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                    icon: const ConnectsIcon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConnectsTextField(label: 'Title', controller: _title),
              const SizedBox(height: 12),
              ConnectsTextField(
                label: 'Message',
                controller: _message,
                maxLines: 5,
              ),
              const SizedBox(height: 12),
              ConnectsChoiceGroup(
                label: 'Priority',
                selected: _priority,
                options: const [
                  FilterOption('High', 'high'),
                  FilterOption('Medium', 'medium'),
                  FilterOption('Low', 'low'),
                ],
                onChanged: (value) => setState(() => _priority = value),
              ),
              const SizedBox(height: 12),
              const Text(
                'Target roles',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role in const ['employee', 'manager', 'admin'])
                    FilterChip(
                      label: Text(_roleLabel(role)),
                      selected: _roles.contains(role),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _roles.add(role);
                        } else {
                          _roles.remove(role);
                        }
                      }),
                    ),
                ],
              ),
              if (companies.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Companies',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final company in companies)
                      FilterChip(
                        label: Text(company.name),
                        selected: _companies.contains(company.id),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _companies.add(company.id);
                          } else {
                            _companies.remove(company.id);
                          }
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ConnectsSwitch(
                    value: _active,
                    onChanged: (value) => setState(() => _active = value),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: colors.danger)),
              ],
              const SizedBox(height: 12),
            ConnectsButton(
              key: const ValueKey('announcement-save'),
              label: _saving
                  ? 'Saving'
                  : editing
                  ? 'Save changes'
                  : 'Create announcement',
              onPressed: _saving ? null : _save,
            ),
            ],
          ),
        ),
      ),
    );
  }
}

String _priorityValue(String label) {
  switch (label.toLowerCase()) {
    case 'high':
      return 'high';
    case 'low':
      return 'low';
    default:
      return 'medium';
  }
}

String _roleLabel(String role) {
  if (role.isEmpty) return role;
  return '${role[0].toUpperCase()}${role.substring(1)}';
}

Future<void> deleteAnnouncement(BuildContext context, AdminCard item) async {
  final id = item.id;
  if (id == null) return;
  final colors = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete announcement'),
      content: Text('Delete "${item.title}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Delete', style: TextStyle(color: colors.danger)),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final error = await runWithAdminBusy(
    context,
    () => AppScope.of(context).writeAdmin(
      method: 'DELETE',
      path: '/announcements/$id/',
    ),
  );
  if (!context.mounted) return;
  if (error == null || error == savedNeedsRefreshMessage) {
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
    Navigator.pop(context);
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
}
