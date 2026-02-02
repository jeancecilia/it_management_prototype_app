import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/features/dashboard/presentation/dashboard_screen.dart';
import 'package:it_management_prototype_app/src/features/insights/presentation/insights_screen.dart';
import 'package:it_management_prototype_app/src/features/onboarding/presentation/onboarding_flow_screen.dart';
import 'package:it_management_prototype_app/src/features/profile/presentation/profile_screen.dart';
import 'package:it_management_prototype_app/src/features/routines/presentation/routines_screen.dart';
import 'package:it_management_prototype_app/src/features/splash/presentation/splash_screen.dart';
import 'package:it_management_prototype_app/src/features/tracking/presentation/tracking_screen.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';
import 'package:it_management_prototype_app/src/widgets/app_shell.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(demoDataProvider.notifier);
  final onboardingCompleted = ref.watch(
    demoDataProvider.select((state) => state.onboardingCompleted),
  );

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(notifier.stream),
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingFlowScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/dashboard',
                name: 'dashboard',
                pageBuilder: (context, state) => const NoTransitionPage(child: DashboardScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/tracking',
                name: 'tracking',
                pageBuilder: (context, state) => const NoTransitionPage(child: TrackingScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/routines',
                name: 'routines',
                pageBuilder: (context, state) => const NoTransitionPage(child: RoutinesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/insights',
                name: 'insights',
                pageBuilder: (context, state) => const NoTransitionPage(child: InsightsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/app/profile',
                name: 'profile',
                pageBuilder: (context, state) => const NoTransitionPage(child: ProfileScreen()),
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isOnboarding = location == '/onboarding';
      final isSplash = location == '/splash';
      final completed = ref.read(
        demoDataProvider.select((s) => s.onboardingCompleted),
      );
      if (!completed && !isOnboarding && !isSplash) {
        return '/onboarding';
      }
      if (completed && (isOnboarding || isSplash)) {
        return '/app/dashboard';
      }
      return null;
    },
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifySub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> notifySub;

  @override
  void dispose() {
    notifySub.cancel();
    super.dispose();
  }
}
