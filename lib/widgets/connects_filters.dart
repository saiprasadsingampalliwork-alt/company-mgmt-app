import 'package:flutter/material.dart';

import 'connects_button.dart';
import '../theme/connects_colors.dart';
import 'connects_icon.dart';

/// The filter row above every admin list: a filter button and one chip per part
/// of [label], which reads like “All status · Hot · All users”.
/// Parts that do not start with “All” are drawn as active.
class ConnectsFilterBar extends StatelessWidget {
  const ConnectsFilterBar({
    super.key,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;

  static bool _isSet(String part) => !part.startsWith('All');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final parts = [
      for (final part in label.split(' · '))
        if (part.trim().isNotEmpty) part.trim(),
    ];
    final count = parts.where(_isSet).length;
    final highlighted = active || count > 0;
    return Semantics(
      button: true,
      label: 'Filters: $label',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 36,
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: highlighted ? colors.primary : colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: highlighted ? colors.primary : colors.border,
                  ),
                ),
                child: SizedBox(
                  height: 36,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        ConnectsIcon(
                          Icons.tune,
                          size: 20,
                          color: highlighted
                              ? Colors.white
                              : colors.textSecondary,
                        ),
                        if (count > 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.black, Colors.black, Colors.transparent],
                    stops: [0, 0.88, 1],
                  ).createShader(bounds),
                  blendMode: BlendMode.dstIn,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final part in parts) ...[
                          _FilterPart(label: part, set: _isSet(part)),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPart extends StatelessWidget {
  const _FilterPart({required this.label, required this.set});

  final String label;
  final bool set;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: set ? colors.soften(colors.primary, 0.08) : colors.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: set ? colors.soften(colors.primary, 0.35) : colors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: set ? FontWeight.w600 : FontWeight.w500,
              color: set ? colors.primary : colors.textSecondary,
            ),
          ),
          const SizedBox(width: 2),
          ConnectsIcon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: set ? colors.primary : colors.textMuted,
          ),
        ],
      ),
    );
  }
}

/// The filter sheet used by the admin lists: handle, title, choices, Show results.
class ConnectsFilterSheet extends StatelessWidget {
  const ConnectsFilterSheet({
    super.key,
    required this.children,
    required this.onApply,
  });

  final List<Widget> children;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = MediaQuery.sizeOf(context).height;
    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filters',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
            ...children,
            const SizedBox(height: 16),
            ConnectsButton(label: 'Show results', onPressed: onApply),
          ],
        ),
      ),
    );
  }
}

/// A [ConnectsFilterSheet] whose fields change the page directly; call the
/// `refresh` passed to [fields] after each change so the sheet shows it too.
Future<void> showLiveFilterSheet(
  BuildContext context,
  List<Widget> Function(VoidCallback refresh) fields,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) => ConnectsFilterSheet(
        onApply: () => Navigator.pop(context),
        children: fields(() => setSheet(() {})),
      ),
    ),
  );
}

class FilterOption {
  const FilterOption(this.label, [String? value]) : value = value ?? label;

  final String label;
  final String value;
}

class ConnectsChoiceGroup extends StatelessWidget {
  const ConnectsChoiceGroup({
    super.key,
    required this.label,
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String selected;
  final List<FilterOption> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                ConnectsFilterChip(
                  label: option.label,
                  selected: option.value == selected,
                  onTap: () => onChanged(option.value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ConnectsFilterChip extends StatelessWidget {
  const ConnectsFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.primary : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
        side: BorderSide(color: selected ? colors.primary : colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
