import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';

/// Root shell that hosts the bottom navigation and shared app bar.
class AppShell extends HookConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    _ShellTab('Dashboard', Icons.grid_view_rounded, '/app/dashboard'),
    _ShellTab('Tracking', Icons.edit_outlined, '/app/tracking'),
    _ShellTab('Routinen', Icons.auto_awesome_motion, '/app/routines'),
    _ShellTab('Insights', Icons.stacked_line_chart, '/app/insights'),
    _ShellTab('Profil', Icons.person_outline, '/app/profile'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoMode = ref.watch(demoDataProvider.select((state) => state.profile.demoMode));
    final disclaimer = AppConstants.neutralDisclaimer;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[shell.currentIndex].label),
        actions: [
          IconButton(
            tooltip: 'Demo-Modus',
            onPressed: () => ref.read(demoDataProvider.notifier).toggleDemoMode(!demoMode),
            icon: Icon(demoMode ? Icons.cloud_done_rounded : Icons.cloud_off_rounded),
          ),
          IconButton(
            tooltip: 'Theme wechseln',
            onPressed: ref.read(demoDataProvider.notifier).toggleThemeMode,
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(32),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 20, right: 20),
            child: Text(
              disclaimer,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orangeAccent),
            ),
          ),
        ),
      ),
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) {
          shell.goBranch(index, initialLocation: index == shell.currentIndex);
        },
        height: 76,
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}
