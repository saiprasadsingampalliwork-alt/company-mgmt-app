import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';

class ConnectsCard extends StatelessWidget {
  const ConnectsCard({
    super.key,
    required this.child,
    this.actions,
    this.padding = const EdgeInsets.all(12),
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: !light || !shadow ? Border.all(color: colors.border) : null,
        boxShadow: shadow && light
            ? const [
                BoxShadow(
                  color: Color(0x1414281E),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x0A14281E),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: padding,
            child: actions == null
                ? child
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [child, actions!],
                  ),
          ),
        ),
      ),
    );
  }
}
