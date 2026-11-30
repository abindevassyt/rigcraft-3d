import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rigcraft_3d/core/network/api_client.dart';
import 'package:rigcraft_3d/core/providers/core_providers.dart';
import 'package:rigcraft_3d/core/widgets/glass_pill_navbar.dart';
import 'package:rigcraft_3d/features/ai_mode/data/ai_mode_repository.dart';
import 'package:rigcraft_3d/features/ai_mode/domain/ai_models.dart';
import 'package:rigcraft_3d/features/ai_mode/presentation/ai_mode_providers.dart';
import 'package:rigcraft_3d/features/auth/presentation/auth_providers.dart';
import 'package:rigcraft_3d/features/home/presentation/home_screen.dart';
import 'package:rigcraft_3d/features/manual_mode/data/catalog_repository.dart';
import 'package:rigcraft_3d/features/manual_mode/presentation/manual_mode_providers.dart';
import 'package:rigcraft_3d/features/viewer_3d/data/asset_cache_service.dart';
import 'package:rigcraft_3d/features/viewer_3d/presentation/viewer_3d_screen.dart';
import 'package:rigcraft_3d/main.dart';

class _WalkthroughAssetCacheService extends AssetCacheService {
  _WalkthroughAssetCacheService({required super.dio});

  @override
  Future<void> clearCache() async {}
}

class _WalkthroughAuthNotifier extends AuthNotifier {
  _WalkthroughAuthNotifier(super.ref);

  @override
  Future<bool> signUp({
    required String email,
    required String username,
    required String password,
    String role = 'BUILDER',
  }) async {
    state = state.copyWith(
      token: 'e2e-jwt-token',
      userId: 'user-1',
      email: email,
      username: username,
      role: role,
    );
    return true;
  }

  @override
  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(
      token: 'e2e-jwt-token',
      userId: 'user-1',
      email: email,
      username: 'e2e_user',
      role: 'BUILDER',
    );
    return true;
  }
}

class _WalkthroughAiRepo extends AiModeRepository {
  _WalkthroughAiRepo() : super(ApiClient());

  @override
  Future<AIGenerateResponse> generateBuilds(
    AIQuestionnaireAnswers answers,
  ) async {
    const cpu = AIReasoningPart(
      partId: 'cpu-1',
      category: 'CPU',
      brand: 'AMD',
      modelName: 'Ryzen 7 7800X3D',
      price: 449.0,
      tdpWatts: 120,
      color: 'Silver',
      dimensionsMm: {'length': 40, 'width': 40, 'height': 4},
      reasoning: 'Best-in-class 3D V-Cache gaming efficiency.',
      anchorSlot: 'mobo_cpu_socket',
    );
    const gpu = AIReasoningPart(
      partId: 'gpu-1',
      category: 'GPU',
      brand: 'NVIDIA',
      modelName: 'RTX 4070 Super',
      price: 599.0,
      tdpWatts: 220,
      color: 'Black',
      dimensionsMm: {'length': 244, 'width': 112, 'height': 40},
      reasoning: 'Strong 1440p raster & DLSS 3 performance.',
      anchorSlot: 'mobo_pcie_x16_primary',
    );
    const fan = AIReasoningPart(
      partId: 'fan-1',
      category: 'Fan',
      brand: 'Noctua',
      modelName: 'NF-A12x25',
      price: 34.90,
      tdpWatts: 2,
      color: 'Black',
      dimensionsMm: {'length': 120, 'width': 120, 'height': 25},
      reasoning: 'Quiet 25mm static-pressure intake.',
      anchorSlot: 'case_fan_front_1',
    );

    return const AIGenerateResponse(
      sessionId: 'e2e-sess',
      builds: [
        TieredBuildOption(
          tierName: 'Best Value',
          tagline: 'Optimal price-to-performance',
          workloadBadge: 'GAMING • 1440p 144FPS',
          totalPrice: 1082.90,
          estimatedWattage: 377,
          recommendedPsuWattage: 500,
          parts: [cpu, gpu, fan],
          compatibilityStatus: 'VALID',
          anchorMap: {
            'cpu-1': 'mobo_cpu_socket',
            'gpu-1': 'mobo_pcie_x16_primary',
            'fan-1': 'case_fan_front_1',
          },
        ),
        TieredBuildOption(
          tierName: 'Max Performance',
          tagline: 'Maximum frame rates',
          workloadBadge: 'GAMING • 1440p 144FPS',
          totalPrice: 1082.90,
          estimatedWattage: 377,
          recommendedPsuWattage: 500,
          parts: [cpu, gpu, fan],
          compatibilityStatus: 'VALID',
          anchorMap: {},
        ),
        TieredBuildOption(
          tierName: 'Aesthetic / Quiet Focus',
          tagline: 'Low-noise acoustics',
          workloadBadge: 'GAMING • 1440p 144FPS',
          totalPrice: 1082.90,
          estimatedWattage: 377,
          recommendedPsuWattage: 500,
          parts: [cpu, gpu, fan],
          compatibilityStatus: 'VALID',
          anchorMap: {},
        ),
      ],
    );
  }
}

class _WalkthroughCatalogRepo extends CatalogRepository {
  _WalkthroughCatalogRepo() : super(ApiClient());

  @override
  Future<List<CatalogPartDto>> fetchParts({
    String? category,
    String query = '',
    String? sortBy,
    String sortOrder = 'asc',
    double? maxPrice,
  }) async {
    return [
      CatalogPartDto(
        id: 'cpu-2',
        category: category ?? 'CPU',
        brand: 'Intel',
        modelName: 'Core i7-14700K',
        releaseYear: 2023,
        bestPrice: 409.0,
        tdpWatts: 253,
        color: 'Silver',
        dimensionsMm: const {'length': 45, 'width': 37.5, 'height': 4.4},
      ),
    ];
  }

  @override
  Future<ValidationSummaryDto> validateBuild(List<String> partIds) async {
    return const ValidationSummaryDto(
      status: 'VALID',
      estimatedWattage: 377,
      recommendedPsuWattage: 500,
      totalPrice: 1082.90,
      errors: [],
      warnings: [],
      collisionPartIds: [],
    );
  }
}

void main() {
  testWidgets(
      'E2E Usability Walkthrough: Auth -> Home -> AI Mode -> Save -> 3D Viewer -> Manual Mode -> Community -> Settings',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => _WalkthroughAuthNotifier(ref)),
          aiModeRepositoryProvider.overrideWithValue(_WalkthroughAiRepo()),
          catalogRepositoryProvider.overrideWithValue(_WalkthroughCatalogRepo()),
          assetCacheServiceProvider.overrideWithValue(
            _WalkthroughAssetCacheService(dio: ApiClient().dio),
          ),
          pcNewsProvider.overrideWith(
            (ref) async => const [
              PcNewsArticle(
                title: 'PCIe 5.0 GPUs & ATX 3.1 Guide',
                source: 'RigCraft Digest',
                category: 'GPU',
                summary: 'Check clearances before upgrading.',
                publishedAt: 'Today',
              ),
            ],
          ),
        ],
        child: const RigCraftApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    // 1. AUTH SCREEN: Switch to Sign Up tab & create account
    expect(find.text('RigCraft 3D — Welcome'), findsOneWidget);
    await tester.tap(find.text('Sign Up'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.enterText(
      find.widgetWithText(TextField, 'Username'),
      'abin_rig',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Email').last,
      'abin@rigcraft.dev',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password (min 6 chars)'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // 2. HOME SCREEN: Verify PC News, Refresh, and Build a PC modal
    expect(find.text('Build a PC'), findsOneWidget);
    expect(find.text('PCIe 5.0 GPUs & ATX 3.1 Guide'), findsOneWidget);
    await tester.tap(find.byTooltip('Refresh News'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Build a PC'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('AI Mode (Guided 25-Question Builder)'), findsOneWidget);
    expect(find.text('Manual Mode (Enthusiast Workbench)'), findsOneWidget);

    // 3. AI MODE: Complete all 5 pillars, generate 3 builds, expand reasoning, Save, and Swap & Edit
    await tester.ensureVisible(find.text('AI Mode (Guided 25-Question Builder)'));
    await tester.tap(find.text('AI Mode (Guided 25-Question Builder)'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('RigCraft 3D — AI Builder'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Next Pillar'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.tap(find.text('Generate 3 Builds'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Best Value'), findsOneWidget);
    expect(find.text('Max Performance'), findsOneWidget);
    expect(find.text('Aesthetic / Quiet Focus'), findsOneWidget);

    // Expand Reasoning Card & Save Build
    await tester.tap(find.text('CPU: AMD Ryzen 7 7800X3D').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.textContaining('3D V-Cache gaming efficiency'),
      findsOneWidget,
    );

    await tester.tap(find.text('Save').first);
    await tester.pump(const Duration(milliseconds: 300));

    // 4. MANUAL MODE: Hand off via "Swap & Edit", test Core PC / Accessories tabs, Picker & Save dialog
    await tester.ensureVisible(find.text('Swap & Edit').first);
    await tester.tap(find.text('Swap & Edit').first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Core PC'), findsOneWidget);
    expect(find.text('Accessories'), findsOneWidget);
    expect(find.text('VALID'), findsOneWidget);

    // Tap Compatibility pill
    await tester.tap(find.text('VALID'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Compatibility: VALID'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump(const Duration(milliseconds: 300));

    // Tap CPU slot -> open searchable picker -> select part
    await tester.tap(find.widgetWithText(ListTile, 'CPU'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Select CPU'), findsOneWidget);
    expect(find.text('Strict Compatibility Filter'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Select').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // Switch to Accessories tab
    await tester.tap(find.text('Accessories'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Monitor'), findsOneWidget);

    // Go back from Manual -> AI Mode -> Home via AppBar back buttons
    await tester.tap(find.byTooltip('Back').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Back').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    // Verify saved build now appears on Home Screen
    expect(find.text('AI Best Value'), findsOneWidget);

    // 5. GLASS PILL NAVBAR: Navigate to Community & Settings
    await tester.tap(find.byIcon(Icons.public_outlined));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Community Hub'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('3D Engine & Graphics'), findsOneWidget);
    expect(find.text('Regional & Commerce'), findsOneWidget);
    expect(find.text('Builder & Compatibility'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('AI & Accessibility'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('AI & Accessibility'), findsOneWidget);

    // Toggle AMOLED theme & Clear 3D Cache button
    await tester.scrollUntilVisible(
      find.text('Clear 3D Cache'),
      -250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Clear 3D Cache'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('3D .glb asset cache cleared.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('AMOLED'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('AMOLED'));
    await tester.pump(const Duration(milliseconds: 300));

    // Scroll to the very last option in Settings and verify it clears the GlassPillNavbar
    await tester.scrollUntilVisible(
      find.text('Colorblind-Safe Compatibility Badges'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -150));
    await tester.pump(const Duration(milliseconds: 300));
    final lastOptionBottom =
        tester.getBottomLeft(find.text('Colorblind-Safe Compatibility Badges')).dy;
    final navbarTop = tester.getTopLeft(find.byType(GlassPillNavbar)).dy;
    expect(lastOptionBottom, lessThan(navbarTop));
    await tester.tap(find.text('Colorblind-Safe Compatibility Badges'));
    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('3D Viewer Screen controls: Chassis/Desk, Glass, X-Ray, Lighting, RGB Effect',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient()),
        ],
        child: const MaterialApp(home: Viewer3DScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Desk'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Glass'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('X-Ray'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Daylight'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('#FF2E63'));
    await tester.pump(const Duration(milliseconds: 200));
  });
}
