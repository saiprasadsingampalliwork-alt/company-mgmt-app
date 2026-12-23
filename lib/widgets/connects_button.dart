import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';
import 'connects_icon.dart';

class ConnectsButton extends StatelessWidget {
  const ConnectsButton({
    super.key,
    this.label = '',
    this.icon,
    this.onPressed,
    this.primary = true,
    this.expand = true,
    this.foreground,
    this.tooltip,
    this.iconAtEnd = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool expand;
  final Color? foreground;
  final String? tooltip;
  final bool iconAtEnd;

  Widget _labelRow(Color textColor) {
    final glyph = icon == null
        ? null
        : ConnectsIcon(icon!, size: 18, color: textColor);
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (glyph != null && !iconAtEnd) ...[
          glyph,
          if (label.isNotEmpty) const SizedBox(width: 6),
        ],
        if (label.isNotEmpty)
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        if (glyph != null && iconAtEnd) ...[
          if (label.isNotEmpty) const SizedBox(width: 6),
          glyph,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    final background = !enabled
        ? colors.raised
        : primary
        ? colors.primary
        : colors.surface;
    final textColor = !enabled
        ? colors.textMuted
        : foreground ?? (primary ? Colors.white : colors.textPrimary);

    final button = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: primary && enabled
            ? BorderSide.none
            : BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: 48,
            minWidth: expand ? double.infinity : 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label.isEmpty ? 12 : 14),
            child: expand
                ? FittedBox(fit: BoxFit.scaleDown, child: _labelRow(textColor))
                : _labelRow(textColor),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
