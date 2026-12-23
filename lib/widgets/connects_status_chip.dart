import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';

class ConnectsStatusChip extends StatelessWidget {
  const ConnectsStatusChip({
    super.key,
    required this.label,
    required this.color,
    this.dot = false,
  });

  final String label;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ChipPainter(
        fill: context.colors.soften(color, 0.11),
        dot: dot ? color : null,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(dot ? 18 : 7, 3, 7, 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
            height: 1.25,
          ),
        ),
      ),
    );
  }
}

class _ChipPainter extends CustomPainter {
  const _ChipPainter({required this.fill, this.dot});

  final Color fill;
  final Color? dot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      Paint()..color = fill,
    );
    if (dot != null) {
      canvas.drawCircle(Offset(10, size.height / 2), 3, Paint()..color = dot!);
    }
  }

  @override
  bool shouldRepaint(_ChipPainter old) => old.fill != fill || old.dot != dot;
}
