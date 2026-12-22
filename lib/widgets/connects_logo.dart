import 'package:flutter/material.dart';

/// The CONNECTS mark used on the sign-in screens and in the drawer.
class ConnectsLogo extends StatelessWidget {
  const ConnectsLogo({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/connects_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
  }
}
