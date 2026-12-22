import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/connects_colors.dart';

/// Digits and a leading plus, ready for a `tel:` link.
Uri? phoneLaunchUri(String number) {
  final cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');
  final local = cleaned.startsWith('+')
      ? '+${cleaned.substring(1).replaceAll('+', '')}'
      : cleaned.replaceAll('+', '');
  if (local.isEmpty || local == '+') return null;
  return Uri(scheme: 'tel', path: local);
}

/// Opens the system dial pad with [number] filled in.
Future<void> openPhoneDialer(BuildContext context, String number) async {
  final uri = phoneLaunchUri(number);
  if (uri == null) {
    _say(context, 'That number cannot be dialed.');
    return;
  }
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      _say(context, 'The phone app could not be opened.');
    }
  } catch (_) {
    if (context.mounted) _say(context, 'The phone app could not be opened.');
  }
}

void _say(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(message)),
  );
}

/// A phone number that opens the dial pad. The rest of a card can still be tapped.
class ConnectsPhone extends StatelessWidget {
  const ConnectsPhone(
    this.number, {
    super.key,
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String number;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = style ?? const TextStyle(fontSize: 13);
    return GestureDetector(
      onTap: () => openPhoneDialer(context, number),
      behavior: HitTestBehavior.opaque,
      child: Text(
        number,
        maxLines: maxLines,
        overflow: overflow,
        style: base.copyWith(
          color: colors.primary,
          decoration: TextDecoration.underline,
          decorationColor: colors.primary,
        ),
      ),
    );
  }
}
