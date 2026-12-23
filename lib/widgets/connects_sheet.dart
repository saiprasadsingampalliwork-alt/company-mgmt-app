import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/connects_colors.dart';
import 'connects_icon.dart';

class ConnectsSheetFrame extends StatelessWidget {
  const ConnectsSheetFrame({
    super.key,
    required this.title,
    required this.child,
    required this.footer,
  });

  final String title;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final header = Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const ConnectsIcon(Icons.close, size: 20),
                ),
              ],
            ),
          );
          final bar = DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: footer,
            ),
          );
          // A short window, or the keyboard, can leave less room than the
          // header and footer. Scroll the whole sheet instead of overflowing.
          if (constraints.maxHeight < 220) {
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                header,
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: child,
                ),
                bar,
              ],
            );
          }
          return Column(
            children: [
              header,
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: child,
                ),
              ),
              bar,
            ],
          );
        },
      ),
    );
  }
}

Future<T?> showConnectsSheet<T>(BuildContext context, Widget sheet) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) {
      final media = MediaQuery.of(context);
      final available =
          media.size.height - media.padding.top - media.viewInsets.bottom - 8;
      final height = math.max(0.0, available);
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(height: height, child: sheet),
      );
    },
  );
}

void showConnectsMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}
