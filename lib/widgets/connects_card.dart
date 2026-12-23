import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';

/// A white panel with a hairline border.
/// [actions] sit in the top-right corner beside the content.
class ConnectsCard extends StatelessWidget {
  const ConnectsCard({
    super.key,
    required this.child,
    this.actions,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 12),
    this.onTap,
    this.color,
    this.shadow = true,
  });

  final Widget child;
  final Widget? actions;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final bool shadow;

  static const radius = 14.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    final body = actions == null
        ? child
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: child),
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Transform.translate(offset: const Offset(6, -6), child: actions),
              ),
            ],
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colors.border),
        boxShadow: shadow && light
            ? const [
                BoxShadow(
                  color: Color(0x0A101828),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(padding: padding, child: body),
        ),
      ),
    );
  }
}
