import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum GlassTier {
  /// Heavy frost (sigma: 24) for Floating Pill Navbar, 3D HUDs, Modals.
  floating,

  /// Medium frost (sigma: 14) for AI Question cards, Settings groups, Drawers.
  panel,

  /// High-FPS lightweight frost (translucent gradient + specular edge) for long lists.
  card,
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.tier = GlassTier.panel,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 18,
    this.borderColor,
    this.glowColor,
    this.width,
    this.height,
  });

  final Widget child;
  final GlassTier tier;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final Color? glowColor;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: tier == GlassTier.card
            ? [
                colors.glassElevatedFill.withValues(alpha: 0.68),
                colors.elevatedSurface.withValues(alpha: 0.82),
              ]
            : [
                Colors.white.withValues(alpha: 0.10),
                colors.glassFill,
              ],
      ),
      border: Border.all(
        color: borderColor ?? colors.glassBorderStart,
        width: tier == GlassTier.floating ? 1.2 : 1.0,
      ),
      boxShadow: [
        if (tier == GlassTier.floating)
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        if (glowColor != null)
          BoxShadow(
            color: glowColor!.withValues(alpha: 0.22),
            blurRadius: 20,
          ),
      ],
    );

    final content = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (tier == GlassTier.card) {
      return ClipRRect(borderRadius: radius, child: content);
    }

    final sigma = tier == GlassTier.floating ? 24.0 : 14.0;
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: content,
      ),
    );
  }
}
