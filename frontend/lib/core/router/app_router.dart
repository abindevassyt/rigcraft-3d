import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accessories/presentation/accessories_screen.dart';
import '../../features/ai_mode/presentation/ai_mode_screen.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/community/presentation/community_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/manual_mode/presentation/manual_mode_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/viewer_3d/presentation/viewer_3d_screen.dart';
import '../../shared/widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

CustomTransitionPage<void> _fadeSlidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<bool>(
    authProvider.select((a) => a.hasEnteredApp),
    (_, __) => refreshNotifier.trigger(),
  );
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/auth',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final hasEntered = ref.read(authProvider).hasEnteredApp;
      final onAuth = state.matchedLocation == '/auth';
      if (!hasEntered && !onAuth) {
        return '/auth';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                pageBuilder: (context, state) =>
                    _fadeSlidePage(state, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                name: 'community',
                pageBuilder: (context, state) =>
                    _fadeSlidePage(state, const CommunityScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                pageBuilder: (context, state) =>
                    _fadeSlidePage(state, const SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/ai',
        name: 'ai_mode',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const AiModeScreen()),
      ),
      GoRoute(
        path: '/manual',
        name: 'manual_mode',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const ManualModeScreen()),
        routes: [
          GoRoute(
            path: 'accessories',
            name: 'accessories',
            parentNavigatorKey: _rootNavigatorKey,
            pageBuilder: (context, state) =>
                _fadeSlidePage(state, const AccessoriesScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/viewer',
        name: 'viewer_3d',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const Viewer3DScreen()),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const AuthScreen()),
      ),
    ],
  );
});
