import 'package:flutter/material.dart';

import '../state/app_model.dart';
import '../theme/connects_colors.dart';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// "Good morning, Name" with today's date, for the top of a dashboard.
class ConnectsGreeting extends StatelessWidget {
  const ConnectsGreeting({super.key, this.name});

  /// Defaults to the signed-in user's first name.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = DateTime.now();
    final part = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final name = (this.name ?? AppScope.of(context).fullName)
        .trim()
        .split(RegExp(r'\s+'))
        .first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name.isEmpty ? part : '$part, $name',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small muted label that heads a group of tiles.
class ConnectsGroupLabel extends StatelessWidget {
  const ConnectsGroupLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          letterSpacing: 0.1,
          fontWeight: FontWeight.w600,
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}
