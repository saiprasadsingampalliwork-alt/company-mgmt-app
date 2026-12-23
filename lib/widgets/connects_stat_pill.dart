import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';
import 'connects_card.dart';
import 'connects_icon.dart';

class ConnectsStatPill extends StatelessWidget {
  const ConnectsStatPill({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.onTap,
    this.selected = false,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          ConnectsIcon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                    letterSpacing: 0.2,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: color,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          if (selected) ConnectsIcon(Icons.check, size: 16, color: color),
        ],
      ),
    );
  }
}
