import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../ai_mode/domain/ai_models.dart';
import '../../auth/presentation/auth_providers.dart';

const _kSavedBuildsKey = 'rigcraft_saved_builds_v1';

@immutable
class SavedBuildRecord {
  const SavedBuildRecord({
    required this.id,
    required this.title,
    required this.mode,
    required this.parts,
    required this.totalPrice,
    required this.estimatedWattage,
    required this.savedAtIso,
    this.isPublic = true,
  });

  final String id;
  final String title;
  final String mode; // AI | MANUAL
  final List<AIReasoningPart> parts;
  final double totalPrice;
  final int estimatedWattage;
  final String savedAtIso;
  final bool isPublic;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'mode': mode,
        'total_price': totalPrice,
        'estimated_wattage': estimatedWattage,
        'saved_at': savedAtIso,
        'is_public': isPublic,
        'parts': parts
            .map(
              (p) => {
                'part_id': p.partId,
                'category': p.category,
                'brand': p.brand,
                'model_name': p.modelName,
                'price': p.price,
                'tdp_watts': p.tdpWatts,
                'color': p.color,
                'dimensions_mm': p.dimensionsMm,
                'model_3d_url': p.model3dUrl,
                'is_hero_3d': p.isHero3d,
                'specs': p.specs,
                'reasoning': p.reasoning,
                'anchor_slot': p.anchorSlot,
              },
            )
            .toList(),
      };

  factory SavedBuildRecord.fromJson(Map<String, dynamic> json) {
    return SavedBuildRecord(
      id: json['id'].toString(),
      title: json['title'] as String? ?? 'Saved Rig',
      mode: json['mode'] as String? ?? 'MANUAL',
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      estimatedWattage: (json['estimated_wattage'] as num?)?.toInt() ?? 0,
      savedAtIso: json['saved_at'] as String? ?? '',
      isPublic: json['is_public'] as bool? ?? true,
      parts: (json['parts'] as List<dynamic>? ?? const [])
          .map((e) => AIReasoningPart.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SavedBuildsNotifier extends StateNotifier<List<SavedBuildRecord>> {
  SavedBuildsNotifier(this._ref) : super(const <SavedBuildRecord>[]) {
    _loadLocal();
  }

  final Ref _ref;

  Future<void> _loadLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kSavedBuildsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = (jsonDecode(raw) as List<dynamic>)
            .map((e) => SavedBuildRecord.fromJson(e as Map<String, dynamic>))
            .toList();
        state = decoded;
      }
    } catch (_) {}
  }

  Future<void> _persistLocal(List<SavedBuildRecord> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kSavedBuildsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<bool> saveBuild({
    required String title,
    required String mode,
    required List<AIReasoningPart> parts,
    required double totalPrice,
    required int estimatedWattage,
    bool isPublic = true,
  }) async {
    final record = SavedBuildRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      mode: mode,
      parts: parts,
      totalPrice: totalPrice,
      estimatedWattage: estimatedWattage,
      savedAtIso: DateTime.now().toIso8601String(),
      isPublic: isPublic,
    );

    final next = [record, ...state];
    state = next;
    await _persistLocal(next);

    // Sync to cloud API if user is authenticated (best-effort)
    final auth = _ref.read(authProvider);
    if (auth.isAuthenticated) {
      try {
        await _ref.read(apiClientProvider).dio.post(
          '/builds',
          data: {
            'title': title,
            'mode': mode,
            'selected_parts': record.toJson()['parts'],
            'selected_accessories': const [],
            'total_price': totalPrice,
            'estimated_wattage': estimatedWattage,
            'is_public': isPublic,
          },
        );
      } catch (_) {
        // Local save already succeeded
      }
    }
    return true;
  }

  Future<void> deleteBuild(String id) async {
    final next = state.where((b) => b.id != id).toList();
    state = next;
    await _persistLocal(next);
  }
}

final savedBuildsProvider =
    StateNotifierProvider<SavedBuildsNotifier, List<SavedBuildRecord>>((ref) {
  return SavedBuildsNotifier(ref);
});
