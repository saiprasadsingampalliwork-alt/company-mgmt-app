import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';
import '../utils/format.dart';
import 'connects_icon.dart';

class ConnectsTextField extends StatelessWidget {
  const ConnectsTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.obscure = false,
    this.suffix,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.helper,
    this.error,
    this.onChanged,
    this.optional = false,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscure;
  final Widget? suffix;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final length = controller?.text.length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text.rich(
            TextSpan(
              text: label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
              children: [
                if (optional)
                  TextSpan(
                    text: ' (Optional)',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: colors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.raised,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: error == null ? colors.border : colors.danger,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            maxLines: obscure ? 1 : maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colors.textPrimary,
            ),
            cursorColor: colors.primary,
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: colors.textMuted,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              suffixIcon: suffix,
              counterText: '',
            ),
          ),
        ),
        if (maxLength != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$length/$maxLength',
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
            ),
          ),
        if (helper != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              helper!,
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error!,
              style: TextStyle(fontSize: 11, color: colors.danger),
            ),
          ),
      ],
    );
  }
}

class ConnectsSearchField extends StatefulWidget {
  const ConnectsSearchField({
    super.key,
    required this.hint,
    required this.controller,
    this.onChanged,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<ConnectsSearchField> createState() => _ConnectsSearchFieldState();
}

class _ConnectsSearchFieldState extends State<ConnectsSearchField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(ConnectsSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    widget.controller.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool get _searching => _focus.hasFocus || widget.controller.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        onChanged: widget.onChanged,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
        ),
        cursorColor: colors.primary,
        decoration: InputDecoration(
          isDense: true,
          hintText: widget.hint,
          hintStyle: TextStyle(fontSize: 14, color: colors.textMuted),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
          prefixIcon: GestureDetector(
            onTap: () {
              if (_searching && widget.controller.text.isEmpty) {
                _focus.unfocus();
              } else {
                _focus.requestFocus();
              }
            },
            child: ConnectsIcon(
              Icons.search,
              size: 22,
              color: _searching ? colors.primary : colors.textMuted,
              active: _searching,
            ),
          ),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  onPressed: () {
                    widget.controller.clear();
                    widget.onChanged?.call('');
                  },
                  icon: ConnectsIcon(
                    Icons.close,
                    size: 16,
                    color: colors.textMuted,
                  ),
                ),
        ),
      ),
    );
  }
}

class ConnectsSelectField extends StatelessWidget {
  const ConnectsSelectField({
    super.key,
    this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder,
  });

  final String? label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final empty = value.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Material(
          color: colors.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await showOptionPicker(
                context,
                title: label ?? 'Choose',
                options: options,
                selected: value,
              );
              if (picked != null) onChanged(picked);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        empty ? (placeholder ?? 'Select') : value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: empty ? colors.textMuted : colors.textPrimary,
                        ),
                      ),
                    ),
                    ConnectsIcon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ConnectsDateField extends StatelessWidget {
  const ConnectsDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Select date',
    this.withTime = false,
    this.error,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String placeholder;
  final bool withTime;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = value == null
        ? (withTime ? 'dd/mm/yyyy, --:--' : placeholder)
        : (withTime ? formatSlashTime(value!) : formatFullDate(value!));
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: error == null ? colors.border : colors.danger,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: value ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked == null || !context.mounted) return;
              if (!withTime) {
                onChanged(picked);
                return;
              }
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(value ?? DateTime.now()),
              );
              if (!context.mounted) return;
              final clock = time ?? const TimeOfDay(hour: 9, minute: 0);
              onChanged(
                DateTime(
                  picked.year,
                  picked.month,
                  picked.day,
                  clock.hour,
                  clock.minute,
                ),
              );
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: value == null
                              ? colors.textMuted
                              : colors.textPrimary,
                        ),
                      ),
                    ),
                    ConnectsIcon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error!,
              style: TextStyle(fontSize: 11, color: colors.danger),
            ),
          ),
      ],
    );
  }
}

class ConnectsCheckGroup extends StatelessWidget {
  const ConnectsCheckGroup({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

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
        for (final option in options)
          InkWell(
            onTap: () {
              final next = Set<String>.from(selected);
              if (!next.add(option)) next.remove(option);
              onChanged(next);
            },
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Checkbox(
                    value: selected.contains(option),
                    onChanged: (_) {
                      final next = Set<String>.from(selected);
                      if (!next.add(option)) next.remove(option);
                      onChanged(next);
                    },
                    visualDensity: VisualDensity.compact,
                  ),
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(fontSize: 13, color: colors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

Future<String?> showOptionPicker(
  BuildContext context, {
  required String title,
  required List<String> options,
  required String selected,
}) {
  final colors = context.colors;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              for (final option in options)
                ListTile(
                  title: Text(option),
                  trailing: option == selected
                      ? ConnectsIcon(Icons.check, color: colors.primary)
                      : null,
                  onTap: () => Navigator.pop(context, option),
                ),
            ],
          ),
        ),
      );
    },
  );
}
