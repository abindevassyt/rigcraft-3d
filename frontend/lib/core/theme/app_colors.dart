import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvasBg,
    required this.elevatedSurface,
    required this.glassFill,
    required this.glassElevatedFill,
    required this.glassBorderStart,
    required this.glassBorderEnd,
    required this.subtleDivider,
    required this.orbCyan,
    required this.orbViolet,
    required this.accentCyan,
    required this.accentViolet,
    required this.activeGlow,
    required this.semanticSuccess,
    required this.semanticWarning,
    required this.semanticError,
    required this.semanticDeal,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.backdropGradientStart,
    required this.backdropGradientEnd,
  });

  final Color canvasBg;
  final Color elevatedSurface;
  final Color glassFill;
  final Color glassElevatedFill;
  final Color glassBorderStart;
  final Color glassBorderEnd;
  final Color subtleDivider;
  final Color orbCyan;
  final Color orbViolet;
  final Color accentCyan;
  final Color accentViolet;
  final Color activeGlow;
  final Color semanticSuccess;
  final Color semanticWarning;
  final Color semanticError;
  final Color semanticDeal;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color backdropGradientStart;
  final Color backdropGradientEnd;

  Color get glassBorder => glassBorderStart;

  static const AppColors dark = AppColors(
    canvasBg: Color(0xFF090B10),
    elevatedSurface: Color(0xFF121620),
    glassFill: Color(0x8C161B26), // 55% opacity
    glassElevatedFill: Color(0xB31E2536), // #1E2536 at 70%
    glassBorderStart: Color(0x38FFFFFF), // #FFFFFF at 22%
    glassBorderEnd: Color(0x0DFFFFFF), // #FFFFFF at 5%
    subtleDivider: Color(0x14FFFFFF), // #FFFFFF at 8%
    orbCyan: Color(0x1A00E5FF), // #00E5FF at 10%
    orbViolet: Color(0x1F8B5CF6), // #8B5CF6 at 12%
    accentCyan: Color(0xFF00E5FF),
    accentViolet: Color(0xFF8B5CF6),
    activeGlow: Color(0x3300E5FF), // #00E5FF at 20%
    semanticSuccess: Color(0xFF10B981),
    semanticWarning: Color(0xFFF59E0B),
    semanticError: Color(0xFFEF4444),
    semanticDeal: Color(0xFF22C55E),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF475569),
    backdropGradientStart: Color(0xFF161D2E),
    backdropGradientEnd: Color(0xFF06080D),
  );

  static const AppColors amoled = AppColors(
    canvasBg: Color(0xFF000000),
    elevatedSurface: Color(0xFF0B0E14),
    glassFill: Color(0x9910141D),
    glassElevatedFill: Color(0xBD182030),
    glassBorderStart: Color(0x38FFFFFF),
    glassBorderEnd: Color(0x0DFFFFFF),
    subtleDivider: Color(0x14FFFFFF),
    orbCyan: Color(0x1400E5FF),
    orbViolet: Color(0x1A8B5CF6),
    accentCyan: Color(0xFF00E5FF),
    accentViolet: Color(0xFF8B5CF6),
    activeGlow: Color(0x3300E5FF),
    semanticSuccess: Color(0xFF10B981),
    semanticWarning: Color(0xFFF59E0B),
    semanticError: Color(0xFFEF4444),
    semanticDeal: Color(0xFF22C55E),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF475569),
    backdropGradientStart: Color(0xFF0D111A),
    backdropGradientEnd: Color(0xFF000000),
  );

  static const AppColors light = AppColors(
    canvasBg: Color(0xFFEEF2F8),
    elevatedSurface: Color(0xFFFFFFFF),
    glassFill: Color(0xA6FFFFFF), // 65% opacity
    glassElevatedFill: Color(0xCCFFFFFF),
    glassBorderStart: Color(0x280F172A),
    glassBorderEnd: Color(0x0A0F172A),
    subtleDivider: Color(0x140F172A),
    orbCyan: Color(0x1A0070F3),
    orbViolet: Color(0x1A8B5CF6),
    accentCyan: Color(0xFF0070F3),
    accentViolet: Color(0xFF7C3AED),
    activeGlow: Color(0x280070F3),
    semanticSuccess: Color(0xFF059669),
    semanticWarning: Color(0xFFD97706),
    semanticError: Color(0xFFDC2626),
    semanticDeal: Color(0xFF16A34A),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    backdropGradientStart: Color(0xFFE2E8F0),
    backdropGradientEnd: Color(0xFFCBD5E1),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? dark;
  }

  @override
  AppColors copyWith({
    Color? canvasBg,
    Color? elevatedSurface,
    Color? glassFill,
    Color? glassElevatedFill,
    Color? glassBorderStart,
    Color? glassBorderEnd,
    Color? subtleDivider,
    Color? orbCyan,
    Color? orbViolet,
    Color? accentCyan,
    Color? accentViolet,
    Color? activeGlow,
    Color? semanticSuccess,
    Color? semanticWarning,
    Color? semanticError,
    Color? semanticDeal,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? backdropGradientStart,
    Color? backdropGradientEnd,
  }) {
    return AppColors(
      canvasBg: canvasBg ?? this.canvasBg,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      glassFill: glassFill ?? this.glassFill,
      glassElevatedFill: glassElevatedFill ?? this.glassElevatedFill,
      glassBorderStart: glassBorderStart ?? this.glassBorderStart,
      glassBorderEnd: glassBorderEnd ?? this.glassBorderEnd,
      subtleDivider: subtleDivider ?? this.subtleDivider,
      orbCyan: orbCyan ?? this.orbCyan,
      orbViolet: orbViolet ?? this.orbViolet,
      accentCyan: accentCyan ?? this.accentCyan,
      accentViolet: accentViolet ?? this.accentViolet,
      activeGlow: activeGlow ?? this.activeGlow,
      semanticSuccess: semanticSuccess ?? this.semanticSuccess,
      semanticWarning: semanticWarning ?? this.semanticWarning,
      semanticError: semanticError ?? this.semanticError,
      semanticDeal: semanticDeal ?? this.semanticDeal,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      backdropGradientStart:
          backdropGradientStart ?? this.backdropGradientStart,
      backdropGradientEnd: backdropGradientEnd ?? this.backdropGradientEnd,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassElevatedFill:
          Color.lerp(glassElevatedFill, other.glassElevatedFill, t)!,
      glassBorderStart:
          Color.lerp(glassBorderStart, other.glassBorderStart, t)!,
      glassBorderEnd: Color.lerp(glassBorderEnd, other.glassBorderEnd, t)!,
      subtleDivider: Color.lerp(subtleDivider, other.subtleDivider, t)!,
      orbCyan: Color.lerp(orbCyan, other.orbCyan, t)!,
      orbViolet: Color.lerp(orbViolet, other.orbViolet, t)!,
      accentCyan: Color.lerp(accentCyan, other.accentCyan, t)!,
      accentViolet: Color.lerp(accentViolet, other.accentViolet, t)!,
      activeGlow: Color.lerp(activeGlow, other.activeGlow, t)!,
      semanticSuccess: Color.lerp(semanticSuccess, other.semanticSuccess, t)!,
      semanticWarning: Color.lerp(semanticWarning, other.semanticWarning, t)!,
      semanticError: Color.lerp(semanticError, other.semanticError, t)!,
      semanticDeal: Color.lerp(semanticDeal, other.semanticDeal, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      backdropGradientStart:
          Color.lerp(backdropGradientStart, other.backdropGradientStart, t)!,
      backdropGradientEnd:
          Color.lerp(backdropGradientEnd, other.backdropGradientEnd, t)!,
    );
  }
}
