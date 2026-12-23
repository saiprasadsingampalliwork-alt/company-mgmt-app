import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';
import 'connects_card.dart';
import 'connects_drawer.dart';
import 'connects_phone.dart';
import 'connects_icon.dart';

/// A compact list row: an initials avatar, the title with its tags, an
/// optional subtitle, and one muted line of details.
class ConnectsRecord extends StatelessWidget {
  const ConnectsRecord({
    super.key,
    required this.title,
    this.avatar,
    this.leading,
    this.tags = const [],
    this.subtitle,
    this.details = const [],
    this.footer,
    this.onTap,
    this.actions,
  });

  final String title;

  /// Name used for the initials avatar; no avatar is drawn when null and
  /// [leading] is null.
  final String? avatar;
  final Widget? leading;
  final List<Widget> tags;
  final Widget? subtitle;

  /// Joined with " · "; blank parts and "-" placeholders are skipped.
  final List<String?> details;
  final Widget? footer;
  final VoidCallback? onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = [
      for (final part in details)
        if (part != null && part.trim().isNotEmpty && part.trim() != '-')
          part.trim(),
    ];
    final lead =
        leading ??
        (avatar == null ? null : ConnectsAvatar(name: avatar!, size: 38));
    return ConnectsCard(
      onTap: onTap,
      actions: actions,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lead != null) ...[lead, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final tagShare = tags.length == 1 ? 0.62 : 0.45;
                    final tagWidth = tags.isEmpty
                        ? 0.0
                        : constraints.maxWidth * tagShare / tags.length;
                    return Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                        ),
                        for (final tag in tags) ...[
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: tagWidth),
                            child: tag,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  DefaultTextStyle.merge(
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                    child: subtitle!,
                  ),
                ],
                if (shown.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    shown.join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
                if (footer != null) ...[const SizedBox(height: 6), footer!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Unassigned", or the assignee's name behind a person icon.
class ConnectsAssignee extends StatelessWidget {
  const ConnectsAssignee(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trimmed = name.trim();
    return Row(
      children: [
        ConnectsIcon(
          trimmed.isEmpty ? Icons.person_off_outlined : Icons.person_outline,
          size: 14,
          color: colors.textMuted,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            trimmed.isEmpty ? 'Unassigned' : trimmed,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: trimmed.isEmpty ? colors.textMuted : colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Text and a dialable phone on one line, e.g. "Website · 98480 81169".
class ConnectsInline extends StatelessWidget {
  const ConnectsInline({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DefaultTextStyle.merge(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('·', style: TextStyle(color: colors.textMuted)),
                  ),
                switch (children[i]) {
                  final Flexible child => child,
                  final ConnectsPhone child => ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.6,
                    ),
                    child: child,
                  ),
                  final child => Flexible(child: child),
                },
              ],
            ],
          );
        },
      ),
    );
  }
}
