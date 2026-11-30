import 'package:flutter/material.dart';

class AppTypography {
  const AppTypography._();

  static const TextStyle displayHeading = TextStyle(
    fontFamily: 'Space Grotesk',
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
  );

  static const TextStyle bodyUi = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
  );

  static const TextStyle monoSpec = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontFeatures: [FontFeature.tabularFigures()],
    fontWeight: FontWeight.w600,
  );
}
