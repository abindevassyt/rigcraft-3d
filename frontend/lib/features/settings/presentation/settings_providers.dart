import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';

const _kSettingsStorageKey = 'rigcraft_app_settings_v1';

@immutable
class AppSettingsState {
  const AppSettingsState({
    // 3D Graphics
    this.renderQuality = 'High',
    this.fpsCap = 60,
    this.localGlbCacheEnabled = true,
    this.defaultView = 'Chassis',
    // Regional
    this.country = 'US',
    this.currency = 'USD',
    this.includeTax = false,
    this.preferredRetailers = const ['Amazon US', 'Newegg'],
    // Builder
    this.strictCompatibility = true,
    this.useMetricUnits = true,
    this.psuHeadroomPercent = 25,
    // AI & Accessibility
    this.aiTone = 'beginner',
    this.reducedMotion = false,
    this.colorblindSafeBadges = false,
  });

  final String renderQuality; // Low | Med | High
  final int fpsCap; // 30 | 60 | 120
  final bool localGlbCacheEnabled;
  final String defaultView; // Chassis | Desk
  final String country;
  final String currency;
  final bool includeTax;
  final List<String> preferredRetailers;
  final bool strictCompatibility;
  final bool useMetricUnits;
  final int psuHeadroomPercent; // 20 | 30 | 40
  final String aiTone; // beginner | enthusiast
  final bool reducedMotion;
  final bool colorblindSafeBadges;

  AppSettingsState copyWith({
    String? renderQuality,
    int? fpsCap,
    bool? localGlbCacheEnabled,
    String? defaultView,
    String? country,
    String? currency,
    bool? includeTax,
    List<String>? preferredRetailers,
    bool? strictCompatibility,
    bool? useMetricUnits,
    int? psuHeadroomPercent,
    String? aiTone,
    bool? reducedMotion,
    bool? colorblindSafeBadges,
  }) {
    return AppSettingsState(
      renderQuality: renderQuality ?? this.renderQuality,
      fpsCap: fpsCap ?? this.fpsCap,
      localGlbCacheEnabled: localGlbCacheEnabled ?? this.localGlbCacheEnabled,
      defaultView: defaultView ?? this.defaultView,
      country: country ?? this.country,
      currency: currency ?? this.currency,
      includeTax: includeTax ?? this.includeTax,
      preferredRetailers: preferredRetailers ?? this.preferredRetailers,
      strictCompatibility: strictCompatibility ?? this.strictCompatibility,
      useMetricUnits: useMetricUnits ?? this.useMetricUnits,
      psuHeadroomPercent: psuHeadroomPercent ?? this.psuHeadroomPercent,
      aiTone: aiTone ?? this.aiTone,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      colorblindSafeBadges: colorblindSafeBadges ?? this.colorblindSafeBadges,
    );
  }

  Map<String, dynamic> toJson() => {
        'renderQuality': renderQuality,
        'fpsCap': fpsCap,
        'localGlbCacheEnabled': localGlbCacheEnabled,
        'defaultView': defaultView,
        'country': country,
        'currency': currency,
        'includeTax': includeTax,
        'preferredRetailers': preferredRetailers,
        'strictCompatibility': strictCompatibility,
        'useMetricUnits': useMetricUnits,
        'psuHeadroomPercent': psuHeadroomPercent,
        'aiTone': aiTone,
        'reducedMotion': reducedMotion,
        'colorblindSafeBadges': colorblindSafeBadges,
      };

  factory AppSettingsState.fromJson(Map<String, dynamic> json) {
    return AppSettingsState(
      renderQuality: json['renderQuality'] as String? ?? 'High',
      fpsCap: (json['fpsCap'] as num?)?.toInt() ?? 60,
      localGlbCacheEnabled: json['localGlbCacheEnabled'] as bool? ?? true,
      defaultView: json['defaultView'] as String? ?? 'Chassis',
      country: json['country'] as String? ?? 'US',
      currency: json['currency'] as String? ?? 'USD',
      includeTax: json['includeTax'] as bool? ?? false,
      preferredRetailers: (json['preferredRetailers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['Amazon US', 'Newegg'],
      strictCompatibility: json['strictCompatibility'] as bool? ?? true,
      useMetricUnits: json['useMetricUnits'] as bool? ?? true,
      psuHeadroomPercent: (json['psuHeadroomPercent'] as num?)?.toInt() ?? 25,
      aiTone: json['aiTone'] as String? ?? 'beginner',
      reducedMotion: json['reducedMotion'] as bool? ?? false,
      colorblindSafeBadges: json['colorblindSafeBadges'] as bool? ?? false,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettingsState> {
  SettingsNotifier(this._ref) : super(const AppSettingsState()) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kSettingsStorageKey);
      if (raw != null && raw.isNotEmpty) {
        state = AppSettingsState.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
  }

  Future<void> update(AppSettingsState next) async {
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSettingsStorageKey, jsonEncode(next.toJson()));
    } catch (_) {}
  }

  void setThemeMode(AppThemeMode mode) {
    _ref.read(themeModeProvider.notifier).state = mode;
  }
}

final appSettingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsState>((ref) {
  return SettingsNotifier(ref);
});
