import 'package:flutter/material.dart';

import '../state/app_model.dart';
import '../theme/connects_colors.dart';
import 'connects_icon.dart';

class ConnectsSectionLabel extends StatelessWidget {
  const ConnectsSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: context.colors.textPrimary,
      ),
    );
  }
}

class ConnectsGrid extends StatelessWidget {
  const ConnectsGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.gap = 8,
  });

  final List<Widget> children;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var index = 0; index < children.length; index += columns) {
      final slice = children.skip(index).take(columns).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) SizedBox(width: gap),
                Expanded(
                  child: column < slice.length
                      ? slice[column]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
      if (index + columns < children.length) {
        rows.add(SizedBox(height: gap));
      }
    }
    return Column(children: rows);
  }
}

class ConnectsSoftIcon extends StatelessWidget {
  const ConnectsSoftIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.soften(color),
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: ConnectsIcon(icon, size: size * 0.7, color: color),
        ),
      ),
    );
  }
}

class ConnectsPage extends StatelessWidget {
  const ConnectsPage({
    super.key,
    required this.children,
    this.gap = 12,
    this.extraBottom = 0,
  });

  final List<Widget> children;
  final double gap;
  final double extraBottom;

  @override
  Widget build(BuildContext context) {
    final compact = AppScope.of(context).compactView;
    final spacing = compact ? 8.0 : gap;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 16,
        compact ? 8 : 12,
        compact ? 12 : 16,
        24 + extraBottom,
      ),
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) SizedBox(height: spacing),
          children[index],
        ],
      ],
    );
  }
}
