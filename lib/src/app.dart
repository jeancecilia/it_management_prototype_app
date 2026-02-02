import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/infra/providers.dart';
import 'package:it_management_prototype_app/src/router/app_router.dart';
import 'package:it_management_prototype_app/src/theme/theme.dart';

class LongevityApp extends HookConsumerWidget {
  const LongevityApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(demoDataProvider.select((state) => state.themeMode));

    return MaterialApp.router(
      title: 'Longevity Compass',
      themeMode: themeMode,
      theme: AppTheme.buildTheme(Brightness.light),
      darkTheme: AppTheme.buildTheme(Brightness.dark),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
