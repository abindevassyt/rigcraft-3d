import 'package:flutter/material.dart';

class AppMotion {
  const AppMotion._();

  static const Duration micro = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration emphasized = Duration(milliseconds: 420);
  static const Duration ambient = Duration(milliseconds: 6000);

  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve morphCurve = Curves.easeInOutQuart;
  static const Curve springCurve = Curves.easeOutBack;

  static const SpringDescription tactileSpring = SpringDescription(
    mass: 1.0,
    stiffness: 320.0,
    damping: 24.0,
  );
}
