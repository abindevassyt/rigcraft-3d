import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rigcraft_3d/features/auth/presentation/auth_providers.dart';
import 'package:rigcraft_3d/features/home/presentation/home_screen.dart';
import 'package:rigcraft_3d/main.dart';

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(super.ref);

  @override
  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(
      token: 'fake-jwt',
      email: email,
      username: 'abin_builder',
      role: 'BUILDER',
    );
    return true;
  }
}

void main() {
  testWidgets(
      'App opens to Login screen, logs in, lands on HomeScreen, and shows Build a PC options',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((ref) => _FakeAuthNotifier(ref)),
          pcNewsProvider.overrideWith(
            (ref) async => const [
              PcNewsArticle(
                title: 'Test GPU News Headline',
                source: 'RigCraft Digest',
                category: 'GPU',
                summary: 'Test summary',
                publishedAt: 'Today',
              ),
            ],
          ),
        ],
        child: const RigCraftApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));

    // 1. Opens directly to Login / Sign Up screen
    expect(find.text('RigCraft 3D — Welcome'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
    expect(find.text('Sign Up'), findsOneWidget);

    // 2. Enter credentials and tap Login
    await tester.enterText(find.byType(TextField).at(0), 'abin@rigcraft.dev');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // 3. Lands on Home Screen
    expect(find.text('Build a PC'), findsOneWidget);
    expect(find.text('Latest PC & Hardware News'), findsOneWidget);
    expect(find.text('Test GPU News Headline'), findsOneWidget);
    expect(find.text('3D View'), findsNothing);

    // 4. Tap Build a PC -> shows AI Mode & Manual Mode options
    await tester.tap(find.text('Build a PC'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('AI Mode (Guided 25-Question Builder)'), findsOneWidget);
    expect(find.text('Manual Mode (Enthusiast Workbench)'), findsOneWidget);

    // 5. Select AI Mode -> navigates to AI Builder
    await tester.ensureVisible(find.text('AI Mode (Guided 25-Question Builder)'));
    await tester.tap(find.text('AI Mode (Guided 25-Question Builder)'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('RigCraft 3D — AI Builder'), findsOneWidget);
  });
}
