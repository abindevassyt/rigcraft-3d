import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rigcraft_3d/features/ai_mode/domain/ai_models.dart';
import 'package:rigcraft_3d/features/manual_mode/presentation/manual_mode_providers.dart';
import 'package:rigcraft_3d/features/manual_mode/presentation/manual_mode_screen.dart';

void main() {
  testWidgets('ManualModeScreen shows Core PC, Accessories tabs, and summary bar',
      (tester) async {
    final notifier = ActiveBuildNotifier();
    notifier.setPart(
      const AIReasoningPart(
        partId: 'cpu-1',
        category: 'CPU',
        brand: 'AMD',
        modelName: 'Ryzen 7 7800X3D',
        price: 449.0,
        tdpWatts: 120,
        color: 'Silver',
        dimensionsMm: {'length': 40, 'width': 40, 'height': 4},
        reasoning: 'Selected',
        anchorSlot: 'mobo_cpu_socket',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeBuildProvider.overrideWith((ref) => notifier),
        ],
        child: const MaterialApp(home: ManualModeScreen()),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Core PC'), findsOneWidget);
    expect(find.text('Accessories'), findsOneWidget);
    expect(find.text('CPU'), findsWidgets);
    expect(find.textContaining('Ryzen 7 7800X3D'), findsOneWidget);
    expect(find.text('\$449.00'), findsOneWidget);

    await tester.tap(find.text('Accessories'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Monitor'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('UPS'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('UPS'), findsOneWidget);
  });
}
