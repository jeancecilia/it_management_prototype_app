import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_strings.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';

class SplashScreen extends HookConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      Future.delayed(const Duration(milliseconds: 1200), () {
        final completed = ref.read(demoDataProvider).onboardingCompleted;
        if (!context.mounted) return;
        context.go(completed ? '/app/dashboard' : '/onboarding');
      });
      return null;
    }, const []);

    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.splashTitle, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(AppStrings.initializing, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
