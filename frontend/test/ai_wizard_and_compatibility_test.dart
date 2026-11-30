import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rigcraft_3d/core/network/api_client.dart';
import 'package:rigcraft_3d/features/ai_mode/data/ai_mode_repository.dart';
import 'package:rigcraft_3d/features/ai_mode/domain/ai_models.dart';
import 'package:rigcraft_3d/features/ai_mode/presentation/ai_mode_providers.dart';
import 'package:rigcraft_3d/features/ai_mode/presentation/ai_mode_screen.dart';
import 'package:rigcraft_3d/features/manual_mode/data/catalog_repository.dart';
import 'package:rigcraft_3d/features/manual_mode/presentation/manual_mode_providers.dart';
import 'package:rigcraft_3d/features/manual_mode/presentation/manual_mode_screen.dart';

class _FakeAiRepo extends AiModeRepository {
  _FakeAiRepo() : super(ApiClient());

  @override
  Future<AIGenerateResponse> generateBuilds(
    AIQuestionnaireAnswers answers,
  ) async {
    const samplePart = AIReasoningPart(
      partId: 'cpu-1',
      category: 'CPU',
      brand: 'AMD',
      modelName: 'Ryzen 7 7800X3D',
      price: 449.0,
      tdpWatts: 120,
      color: 'Silver',
      dimensionsMm: {'length': 40, 'width': 40, 'height': 4},
      reasoning: 'Top gaming efficiency.',
      anchorSlot: 'mobo_cpu_socket',
    );
    return const AIGenerateResponse(
      sessionId: 'sess-1',
      builds: [
        TieredBuildOption(
          tierName: 'Best Value',
          tagline: 'Value optimized',
          workloadBadge: 'GAMING • 1440p 144FPS',
          totalPrice: 449.0,
          estimatedWattage: 155,
          recommendedPsuWattage: 200,
          parts: [samplePart],
          compatibilityStatus: 'VALID',
          anchorMap: {'cpu-1': 'mobo_cpu_socket'},
        ),
        TieredBuildOption(
          tierName: 'Max Performance',
          tagline: 'Max FPS',
          workloadBadge: 'GAMING • 1440p 144FPS',
          totalPrice: 449.0,
          estimatedWattage: 155,
          recommendedPsuWattage: 200,
          parts: [samplePart],
          compatibilityStatus: 'VALID',
          anchorMap: {'cpu-1': 'mobo_cpu_socket'},
        ),
        TieredBuildOption(
          tierName: 'Aesthetic / Quiet Focus',
          tagline: 'Silent build',
          workloadBadge: 'GAMING • 1440p 144FPS',
          totalPrice: 449.0,
          estimatedWattage: 155,
          recommendedPsuWattage: 200,
          parts: [samplePart],
          compatibilityStatus: 'VALID',
          anchorMap: {'cpu-1': 'mobo_cpu_socket'},
        ),
      ],
    );
  }
}

void main() {
  testWidgets('AI 5-pillar wizard flow submits and renders 3 Tiered Build Cards',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiModeRepositoryProvider.overrideWithValue(_FakeAiRepo()),
        ],
        child: const MaterialApp(home: AiModeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Advance across all 5 pillars
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Next Pillar'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Generate 3 Builds'), findsOneWidget);
    await tester.tap(find.text('Generate 3 Builds'));
    await tester.pumpAndSettle();

    expect(find.text('Best Value'), findsOneWidget);
  });

  testWidgets('ManualModeScreen shows compatibility ERROR pill and collision alert',
      (tester) async {
    final notifier = ActiveBuildNotifier();
    notifier.setPart(
      const AIReasoningPart(
        partId: 'gpu-huge',
        category: 'GPU',
        brand: 'ASUS',
        modelName: 'Massive GPU',
        price: 1099.0,
        tdpWatts: 320,
        color: 'Black',
        dimensionsMm: {'length': 350, 'width': 150, 'height': 72},
        reasoning: 'Test',
        anchorSlot: 'mobo_pcie_x16_primary',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeBuildProvider.overrideWith((ref) => notifier),
          buildValidationProvider.overrideWith(
            (ref) async => const ValidationSummaryDto(
              status: 'ERROR',
              estimatedWattage: 355,
              recommendedPsuWattage: 450,
              totalPrice: 1099.0,
              errors: ['GPU length exceeds Case max_gpu_length_mm'],
              warnings: [],
              collisionPartIds: ['gpu-huge'],
            ),
          ),
        ],
        child: const MaterialApp(home: ManualModeScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ERROR'), findsOneWidget);
    await tester.tap(find.text('ERROR'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.textContaining('GPU length exceeds Case max_gpu_length_mm'),
      findsOneWidget,
    );
  });
}
