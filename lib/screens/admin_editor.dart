import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../models/admin_snapshot.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';

enum EditorKind {
  text,
  secret,
  lines,
  number,
  choice,
  date,
  toggle,
  person,
  company,
  tags,
  checks,
  heading,
  upload,
}

class EditorChoice {
  const EditorChoice(this.value, this.label);

  final String value;
  final String label;
}

class EditorField {
  const EditorField({
    required this.key,
    required this.label,
    this.kind = EditorKind.text,
    this.initialText = '',
    this.initialBool = false,
    this.initialDate,
    this.initialId,
    this.required = false,
    this.choices = const [],
    this.companyName,
    this.hint = '',
    this.placeholder = '',
    this.initialItems = const [],
    this.uploadPath,
    this.withTime = false,
    this.maxLength,
    this.optional = false,
  });

  final String key;
  final String label;
  final EditorKind kind;
  final String initialText;
  final bool initialBool;
  final DateTime? initialDate;
  final int? initialId;
  final bool required;
  final List<EditorChoice> choices;

  /// Limits the employee list to one company. An empty match shows everyone.
  final String? companyName;
  final String hint;

  /// Shown when a choice or person field has nothing selected.
  final String placeholder;
  final List<String> initialItems;

  /// Website upload route, such as `/projects/upload_cover_image/`.
  final String? uploadPath;

  /// A date field also asks for a time and sends a full timestamp.
  final bool withTime;
  final int? maxLength;

  /// Adds “(Optional)” beside the label.
  final bool optional;
}

/// Opens the shared admin form. [onSave] returns an error, or null when saved.
Future<void> showAdminEditor({
  required BuildContext context,
  required String title,
  required List<EditorField> fields,
  required Future<String?> Function(Map<String, Object?> values) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => _AdminEditor(title: title, fields: fields, onSave: onSave),
  );
}

class _AdminEditor extends StatefulWidget {
  const _AdminEditor({
    required this.title,
    required this.fields,
    required this.onSave,
  });

  final String title;
  final List<EditorField> fields;
  final Future<String?> Function(Map<String, Object?> values) onSave;

  @override
  State<_AdminEditor> createState() => _AdminEditorState();
}

class _AdminEditorState extends State<_AdminEditor> {
  final _controllers = <String, TextEditingController>{};
  final _dates = <String, DateTime?>{};
  final _toggles = <String, bool>{};
  final _picks = <String, String>{};
  final _tags = <String, List<String>>{};
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      switch (field.kind) {
        case EditorKind.text:
        case EditorKind.secret:
        case EditorKind.lines:
        case EditorKind.number:
        case EditorKind.upload:
          _controllers[field.key] = TextEditingController(text: field.initialText);
        case EditorKind.date:
          _dates[field.key] = field.initialDate;
        case EditorKind.toggle:
          _toggles[field.key] = field.initialBool;
        case EditorKind.choice:
          _picks[field.key] = field.initialText;
        case EditorKind.person:
        case EditorKind.company:
          _picks[field.key] = field.initialId?.toString() ?? '';
        case EditorKind.tags:
          _tags[field.key] = [...field.initialItems];
          _controllers['draft:${field.key}'] = TextEditingController();
        case EditorKind.checks:
          _tags[field.key] = [...field.initialItems];
          _controllers['extra:${field.key}'] = TextEditingController(
            text: field.initialText,
          );
        case EditorKind.heading:
          break;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, Object?> _values() {
    final values = <String, Object?>{};
    for (final field in widget.fields) {
      switch (field.kind) {
        case EditorKind.text:
        case EditorKind.secret:
        case EditorKind.lines:
        case EditorKind.number:
        case EditorKind.upload:
        case EditorKind.choice:
          values[field.key] = field.kind == EditorKind.choice
              ? (_picks[field.key] ?? '')
              : _controllers[field.key]!.text.trim();
        case EditorKind.date:
          final date = _dates[field.key];
          values[field.key] = date == null
              ? ''
              : field.withTime
              ? _isoTime(date)
              : _iso(date);
        case EditorKind.toggle:
          values[field.key] = _toggles[field.key] ?? false;
        case EditorKind.person:
        case EditorKind.company:
          values[field.key] = int.tryParse(_picks[field.key] ?? '');
        case EditorKind.tags:
          values[field.key] = [...?_tags[field.key]];
        case EditorKind.checks:
          values[field.key] = [...?_tags[field.key]];
          values['${field.key}__custom'] =
              _controllers['extra:${field.key}']?.text.trim() ?? '';
        case EditorKind.heading:
          break;
      }
    }
    return values;
  }

  String? _missing() {
    for (final field in widget.fields) {
      if (!field.required) continue;
      final value = _values()[field.key];
      final empty =
          value == null ||
          (value is String && value.trim().isEmpty) ||
          (value is List && value.isEmpty);
      if (empty) return '${field.label} is required.';
    }
    return null;
  }

  Future<void> _upload(EditorField field) async {
    final path = field.uploadPath;
    if (path == null || _saving) return;
    final file = await FilePicker.pickFile(type: FileType.image);
    if (!mounted || file == null) return;
    late final List<int> bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not read that file.');
      return;
    }
    if (!mounted) return;
    if (bytes.length > 10 * 1024 * 1024) {
      setState(() => _error = 'Image size should be less than 10MB.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final url = await runWithAdminBusy(
        context,
        () => AppScope.of(context).uploadProjectImage(
          path: path,
          bytes: bytes,
          filename: file.name,
        ),
      );
      if (!mounted) return;
      _controllers[field.key]!.text = url;
      setState(() => _saving = false);
    } on AdminApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Failed to upload the image.';
      });
    }
  }

  Future<void> _save() async {
    final missing = _missing();
    if (missing != null) {
      setState(() => _error = missing);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(_values());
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
    final height = MediaQuery.sizeOf(context).height * 0.92;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: colors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SizedBox(
            height: height,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: _saving ? null : () => Navigator.pop(context),
                        icon: const ConnectsIcon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final field in widget.fields) ...[
                        _field(field),
                        const SizedBox(height: 12),
                      ],
                      if (_error != null) ...[
                        Text(
                          _error!,
                          style: TextStyle(color: colors.danger, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                      ],
                      ConnectsButton(
                        key: const ValueKey('admin-record-save'),
                        label: _saving ? 'Saving...' : 'Save',
                        onPressed: _saving ? null : _save,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(EditorField field) {
    switch (field.kind) {
      case EditorKind.text:
      case EditorKind.secret:
      case EditorKind.lines:
      case EditorKind.number:
        return ConnectsTextField(
          label: field.label,
          controller: _controllers[field.key],
          obscure: field.kind == EditorKind.secret,
          maxLines: field.kind == EditorKind.lines ? 4 : 1,
          keyboardType: field.kind == EditorKind.number
              ? const TextInputType.numberWithOptions(decimal: true)
              : null,
          hint: field.hint.isEmpty ? null : field.hint,
          maxLength: field.maxLength,
          optional: field.optional,
        );
      case EditorKind.date:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConnectsDateField(
              label: field.optional ? '${field.label} (Optional)' : field.label,
              value: _dates[field.key],
              withTime: field.withTime,
              placeholder: field.placeholder.isEmpty
                  ? 'Select date'
                  : field.placeholder,
              onChanged: (value) => setState(() => _dates[field.key] = value),
            ),
            if (field.hint.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                field.hint,
                style: TextStyle(fontSize: 11, color: context.colors.textMuted),
              ),
            ],
          ],
        );
      case EditorKind.toggle:
        return Row(
          children: [
            Expanded(
              child: Text(
                field.label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            ConnectsSwitch(
              value: _toggles[field.key] ?? false,
              onChanged: (value) => setState(() => _toggles[field.key] = value),
            ),
          ],
        );
      case EditorKind.upload:
        return _UploadField(
          label: field.label,
          hint: field.hint,
          controller: _controllers[field.key]!,
          enabled: !_saving,
          onUpload: () => _upload(field),
        );
      case EditorKind.checks:
        final selected = _tags[field.key] ?? const <String>[];
        final custom = field.choices.any((choice) => choice.value == 'custom');
        return _CheckEditor(
          label: field.label,
          hint: field.hint,
          choices: field.choices,
          selected: selected,
          customText: custom ? _controllers['extra:${field.key}'] : null,
          showCustom: selected.contains('custom'),
          onToggle: (value) => setState(() {
            final next = [...?_tags[field.key]];
            if (next.contains(value)) {
              next.remove(value);
            } else {
              next.add(value);
            }
            _tags[field.key] = next;
          }),
        );
      case EditorKind.tags:
        return _TagEditor(
          label: field.label,
          hint: field.hint,
          values: _tags[field.key] ?? const [],
          draft: _controllers['draft:${field.key}']!,
          onAdd: (value) => setState(() {
            _tags[field.key] = [...?_tags[field.key], value];
          }),
          onRemove: (index) => setState(() {
            final next = [...?_tags[field.key]]..removeAt(index);
            _tags[field.key] = next;
          }),
        );
      case EditorKind.choice:
      case EditorKind.person:
      case EditorKind.company:
        return _SelectField(
          label: field.label,
          value: _labelFor(field),
          hint: field.hint,
          onTap: () => _pick(field),
        );
      case EditorKind.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            field.label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.colors.textPrimary,
            ),
          ),
        );
    }
  }

  String _labelFor(EditorField field) {
    final selected = _picks[field.key] ?? '';
    if (selected.isEmpty) {
      return field.placeholder.isEmpty ? 'Select' : field.placeholder;
    }
    for (final choice in _options(field)) {
      if (choice.value == selected) return choice.label;
    }
    return selected;
  }

  List<EditorChoice> _options(EditorField field) {
    if (field.kind == EditorKind.choice) return field.choices;
    final model = AppScope.of(context);
    final snapshot = model.adminSnapshot ?? model.staffSnapshot;
    if (field.kind == EditorKind.company) {
      return [
        for (final company in snapshot?.companies ?? const <AdminCompany>[])
          EditorChoice('${company.id}', company.name),
      ];
    }
    final named = field.companyName;
    final List<AdminPerson> source;
    if (model.adminSnapshot != null) {
      final people = snapshot?.users ?? const <AdminPerson>[];
      final matched = named == null
          ? people
          : people.where((person) => person.company == named).toList();
      source = matched.isEmpty ? people : matched;
    } else if (named == null) {
      source = snapshot?.users ?? const <AdminPerson>[];
    } else {
      source = snapshot?.peopleIn(named) ?? const <AdminPerson>[];
    }
    return [
      for (final person in source)
        if (person.recordId != null)
          EditorChoice('${person.recordId}', person.name),
    ];
  }

  Future<void> _pick(EditorField field) async {
    final options = _options(field);
    if (options.isEmpty) {
      setState(() => _error = 'Nothing to choose for ${field.label}.');
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.background,
      builder: (context) => _ChoiceList(title: field.label, options: options),
    );
    if (picked == null || !mounted) return;
    setState(() => _picks[field.key] = picked);
  }
}

class _SelectField extends StatelessWidget {
  const _SelectField({
    required this.label,
    required this.value,
    required this.onTap,
    this.hint = '',
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Material(
          color: colors.raised,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  ConnectsIcon(Icons.expand_more, color: colors.textMuted),
                ],
              ),
            ),
          ),
        ),
        if (hint.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            hint,
            style: TextStyle(fontSize: 11, color: colors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({required this.title, required this.options});

  final String title;
  final List<EditorChoice> options;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.6;
    return SafeArea(
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return ListTile(
                    title: Text(option.label),
                    onTap: () => Navigator.pop(context, option.value),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool adminCanWrite(BuildContext context) {
  final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
  return scope?.notifier?.isAdmin ?? false;
}

bool signedInManager(BuildContext context) {
  final model = context
      .dependOnInheritedWidgetOfExactType<AppScope>()
      ?.notifier;
  if (model == null || model.isAdmin) return false;
  return model.staffSnapshot?.isManager ?? false;
}

bool _signedInAccount(BuildContext context) {
  final model = context
      .dependOnInheritedWidgetOfExactType<AppScope>()
      ?.notifier;
  if (model == null) return false;
  return model.isAdmin || model.staffSnapshot != null;
}

String _iso(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _isoTime(DateTime date) {
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = offset.inHours.abs().toString().padLeft(2, '0');
  final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
  return '${local.year}-$month-${day}T$hour:$minute:00$sign$hours:$minutes';
}

/// Pins the create action to the bottom-right corner for an admin.
/// Staff screens keep the page as it is unless [forApplicant], [forManager],
/// or [forStaff] is set.
class AdminCreateFab extends StatelessWidget {
  const AdminCreateFab({
    super.key,
    required this.label,
    required this.onPressed,
    required this.child,
    this.forApplicant = false,
    this.forManager = false,
    this.forStaff = false,
    this.importLabel,
    this.onImport,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  /// Adds a circled import action beside create, shown to the same accounts.
  final String? importLabel;
  final VoidCallback? onImport;

  /// Shows the button for a staff or manager account.
  final bool forApplicant;

  /// Shows the button for an admin or a manager. Employees stay without it.
  final bool forManager;

  /// Shows the button for an admin, a manager, or an employee.
  final bool forStaff;

  @override
  Widget build(BuildContext context) {
    final admin = adminCanWrite(context);
    final visible = forApplicant
        ? !admin
        : forStaff
        ? _signedInAccount(context)
        : forManager
        ? admin || signedInManager(context)
        : admin;
    if (!visible) return child;
    final colors = context.colors;
    final bottom = 16 + MediaQuery.viewPaddingOf(context).bottom;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final inBar = onImport != null && ConnectsBarAction.available(context);
    return Stack(
      children: [
        if (inBar)
          ConnectsBarAction(
            tooltip: importLabel ?? 'Import',
            icon: Icons.upload_file_outlined,
            onPressed: onImport!,
            child: child,
          )
        else
          child,
        if (onImport != null && !inBar)
          Positioned(
            right: 22,
            bottom: bottom + 56 + 12,
            child: Tooltip(
              message: importLabel ?? 'Import',
              child: Material(
                color: colors.surface,
                elevation: 2,
                shadowColor: const Color(0x40101828),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.border),
                ),
                child: InkWell(
                  onTap: onImport,
                  customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: ConnectsIcon(Icons.upload_file_outlined, color: colors.primary, size: 21),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          right: 16,
          bottom: bottom,
          child: Tooltip(
            message: label,
            child: Material(
              color: colors.primary,
              elevation: 3,
              shadowColor: colors.soften(colors.primary, 0.5),
              shape: shape,
              child: InkWell(
                onTap: onPressed,
                customBorder: shape,
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: ConnectsIcon(Icons.add, color: Colors.white, size: 26),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AdminWriteBar extends StatelessWidget {
  const AdminWriteBar({
    super.key,
    this.onEdit,
    this.onDelete,
    this.onApprove,
    this.onReject,
    this.convertLabel,
    this.onConvert,
    this.toggleLabel,
    this.onToggle,
    this.forApplicant = false,
    this.forManager = false,
    this.forStaff = false,
    this.inline = false,
  });

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final String? convertLabel;
  final VoidCallback? onConvert;
  final String? toggleLabel;
  final VoidCallback? onToggle;

  /// Shows the given actions for a staff or manager account.
  final bool forApplicant;

  /// Shows the given actions for an admin or a manager. Employees stay read-only.
  final bool forManager;

  /// Shows the given actions for an admin, a manager, or an employee.
  final bool forStaff;

  /// Lays Approve and Reject out in a row, for a card footer.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final admin = adminCanWrite(context);
    final visible = forApplicant
        ? !admin
        : forStaff
        ? _signedInAccount(context)
        : forManager
        ? admin || signedInManager(context)
        : admin;
    if (!visible) return const SizedBox.shrink();
    final colors = context.colors;
    final turningOff = toggleLabel == 'Deactivate';
    final menu = <ConnectsMenuEntry>[
      if (onEdit != null)
        ConnectsMenuEntry('Edit', Icons.edit_outlined, colors.textPrimary, onEdit!),
      if (onConvert != null && convertLabel != null)
        ConnectsMenuEntry(convertLabel!, Icons.arrow_forward, colors.textPrimary, onConvert!),
      if (onToggle != null && toggleLabel != null)
        ConnectsMenuEntry(
          toggleLabel!,
          turningOff ? Icons.person_off_outlined : Icons.how_to_reg_outlined,
          colors.textPrimary,
          onToggle!,
        ),
      if (onDelete != null)
        ConnectsMenuEntry('Delete', Icons.delete_outline, colors.danger, onDelete!, destructive: true),
    ];
    final quick = <Widget>[
      if (onApprove != null)
        _QuickAction(
          tooltip: 'Approve',
          icon: Icons.check,
          color: colors.success,
          onTap: onApprove!,
          wide: inline,
        ),
      if (onReject != null)
        _QuickAction(
          tooltip: 'Reject',
          icon: Icons.close,
          color: colors.danger,
          onTap: onReject!,
          wide: inline,
        ),
    ];
    if (inline) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < quick.length; index++) ...[
            if (index > 0) const SizedBox(width: 6),
            quick[index],
          ],
        ],
      );
    }
    if (menu.isEmpty && quick.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (menu.isNotEmpty) ConnectsActionMenu(entries: menu),
        for (final action in quick) ...[const SizedBox(height: 6), action],
      ],
    );
  }
}

class ConnectsMenuEntry {
  const ConnectsMenuEntry(this.label, this.icon, this.color, this.onTap, {this.destructive = false});

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool destructive;
}

/// The “⋯” button on a card. Each item carries its label as a tooltip too.
class ConnectsActionMenu extends StatelessWidget {
  const ConnectsActionMenu({super.key, required this.entries});

  final List<ConnectsMenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: 36,
      height: 36,
      child: PopupMenuButton<int>(
        tooltip: 'More actions',
        padding: EdgeInsets.zero,
        position: PopupMenuPosition.under,
        icon: ConnectsIcon(Icons.more_horiz, size: 20, color: colors.textMuted),
        onSelected: (index) => entries[index].onTap(),
        itemBuilder: (context) => [
          for (var index = 0; index < entries.length; index++) ...[
            if (entries[index].destructive && index > 0) const PopupMenuDivider(height: 8),
            PopupMenuItem<int>(
              value: index,
              height: 44,
              child: Tooltip(
                message: entries[index].label,
                excludeFromSemantics: true,
                child: Row(
                  children: [
                    ConnectsIcon(entries[index].icon, size: 19, color: entries[index].color),
                    const SizedBox(width: 12),
                    Text(
                      entries[index].label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: entries[index].color,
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

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
    this.wide = false,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final shape = wide
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))
        : const CircleBorder();
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.1),
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            width: wide ? 48 : 36,
            height: wide ? 32 : 36,
            child: ConnectsIcon(icon, size: wide ? 18 : 19, color: color),
          ),
        ),
      ),
    );
  }
}

/// Covers the screen while [action] talks to the server.
/// Back and every other control stay blocked until it finishes.
Future<T> runWithAdminBusy<T>(
  BuildContext context,
  Future<T> Function() action,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (context) => const PopScope(
      canPop: false,
      child: Center(
        child: SizedBox(
          width: 56,
          height: 56,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    ),
  );
  navigator.push(route);
  try {
    return await action();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

class _UploadField extends StatelessWidget {
  const _UploadField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    required this.onUpload,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        if (hint.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(fontSize: 11, color: colors.textMuted),
          ),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: enabled ? onUpload : null,
            icon: const ConnectsIcon(Icons.upload_outlined),
            label: const Text('Upload file'),
          ),
        ),
        const SizedBox(height: 8),
        ConnectsTextField(
          label: 'Or enter image URL',
          hint: 'https://example.com/image.jpg',
          controller: controller,
        ),
      ],
    );
  }
}

class _TagEditor extends StatelessWidget {
  const _TagEditor({
    required this.label,
    required this.hint,
    required this.values,
    required this.draft,
    required this.onAdd,
    required this.onRemove,
  });

  final String label;
  final String hint;
  final List<String> values;
  final TextEditingController draft;
  final ValueChanged<String> onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: ConnectsTextField(
                hint: hint.isEmpty ? null : hint,
                controller: draft,
              ),
            ),
            IconButton(
              tooltip: 'Add',
              onPressed: () {
                final value = draft.text.trim();
                if (value.isEmpty) return;
                draft.clear();
                onAdd(value);
              },
              icon: ConnectsIcon(Icons.add, color: colors.primary),
            ),
          ],
        ),
        if (values.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var index = 0; index < values.length; index++)
                InputChip(
                  label: Text(values[index]),
                  onDeleted: () => onRemove(index),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CheckEditor extends StatelessWidget {
  const _CheckEditor({
    required this.label,
    required this.hint,
    required this.choices,
    required this.selected,
    required this.customText,
    required this.showCustom,
    required this.onToggle,
  });

  final String label;
  final String hint;
  final List<EditorChoice> choices;
  final List<String> selected;
  final TextEditingController? customText;
  final bool showCustom;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        if (hint.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(hint, style: TextStyle(fontSize: 11, color: colors.textMuted)),
        ],
        const SizedBox(height: 6),
        for (final choice in choices)
          InkWell(
            onTap: () => onToggle(choice.value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: selected.contains(choice.value),
                      onChanged: (_) => onToggle(choice.value),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      choice.label,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (showCustom && customText != null) ...[
          const SizedBox(height: 8),
          ConnectsTextField(
            label: 'Other services',
            hint: 'Name the service that is not in the list',
            controller: customText,
          ),
        ],
      ],
    );
  }
}
