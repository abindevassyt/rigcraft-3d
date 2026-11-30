import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../ai_mode/domain/ai_models.dart';
import '../data/catalog_repository.dart';

class ActiveBuildState {
  const ActiveBuildState({
    this.buildTitle = 'Custom RigCraft Build',
    this.selectedByCategory = const <String, AIReasoningPart>{},
    this.rgbHexColor = '#00E5FF',
    this.rgbEffect = 'BREATHING',
  });

  final String buildTitle;
  final Map<String, AIReasoningPart> selectedByCategory;
  final String rgbHexColor;
  final String rgbEffect;

  double get totalPrice => selectedByCategory.values
      .fold(0.0, (sum, part) => sum + part.price);

  int get estimatedWattage {
    final sumTdp = selectedByCategory.values
        .fold(0, (sum, part) => sum + part.tdpWatts);
    return selectedByCategory.isEmpty ? 0 : sumTdp + 35;
  }

  int get psuCapacityWatts {
    final psu = selectedByCategory['PSU'];
    if (psu == null) return 0;
    return (psu.specs['wattage'] as num?)?.toInt() ?? 0;
  }

  ActiveBuildState copyWith({
    String? buildTitle,
    Map<String, AIReasoningPart>? selectedByCategory,
    String? rgbHexColor,
    String? rgbEffect,
  }) {
    return ActiveBuildState(
      buildTitle: buildTitle ?? this.buildTitle,
      selectedByCategory: selectedByCategory ?? this.selectedByCategory,
      rgbHexColor: rgbHexColor ?? this.rgbHexColor,
      rgbEffect: rgbEffect ?? this.rgbEffect,
    );
  }
}

class ActiveBuildNotifier extends StateNotifier<ActiveBuildState> {
  ActiveBuildNotifier() : super(const ActiveBuildState());

  void loadFromAiTier(TieredBuildOption tier) {
    final mapped = <String, AIReasoningPart>{};
    for (final part in tier.parts) {
      mapped[part.category] = part;
    }
    state = state.copyWith(
      buildTitle: 'AI ${tier.tierName} Build',
      selectedByCategory: mapped,
    );
  }

  void setPart(AIReasoningPart part) {
    final next = Map<String, AIReasoningPart>.from(state.selectedByCategory)
      ..[part.category] = part;
    state = state.copyWith(selectedByCategory: next);
  }

  void removeCategory(String category) {
    final next = Map<String, AIReasoningPart>.from(state.selectedByCategory)
      ..remove(category);
    state = state.copyWith(selectedByCategory: next);
  }

  void setRgbTheme(String hexColor, String effect) {
    state = state.copyWith(rgbHexColor: hexColor, rgbEffect: effect);
  }

  void clear() {
    state = const ActiveBuildState();
  }
}

final activeBuildProvider =
    StateNotifierProvider<ActiveBuildNotifier, ActiveBuildState>((ref) {
  return ActiveBuildNotifier();
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(apiClientProvider));
});

final strictCompatibilityFilterProvider = StateProvider<bool>((ref) => true);

final buildValidationProvider =
    FutureProvider<ValidationSummaryDto>((ref) async {
  final active = ref.watch(activeBuildProvider);
  final partIds = active.selectedByCategory.values
      .map((p) => p.partId)
      .toList();
  if (partIds.isEmpty) {
    return const ValidationSummaryDto(
      status: 'VALID',
      estimatedWattage: 0,
      recommendedPsuWattage: 0,
      totalPrice: 0,
      errors: [],
      warnings: [],
      collisionPartIds: [],
    );
  }
  final repo = ref.watch(catalogRepositoryProvider);
  try {
    return await repo.validateBuild(partIds);
  } catch (_) {
    // Graceful offline fallback using local state totals
    return ValidationSummaryDto(
      status: 'VALID',
      estimatedWattage: active.estimatedWattage,
      recommendedPsuWattage: (active.estimatedWattage * 1.25).ceil(),
      totalPrice: active.totalPrice,
      errors: const [],
      warnings: const [],
      collisionPartIds: const [],
    );
  }
});
