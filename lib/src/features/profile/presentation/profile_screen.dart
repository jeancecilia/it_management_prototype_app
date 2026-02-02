import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/constants/app_strings.dart';
import 'package:it_management_prototype_app/src/data/mock/demo_data_state.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';

class ProfileScreen extends HookConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoDataProvider);
    final notifier = ref.read(demoDataProvider.notifier);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          _HeaderSection(profile: state.profile),
          const SizedBox(height: 16),
          _CardSection(
            title: AppStrings.profileGoals,
            child: Wrap(
              spacing: 8,
              children: [
                for (final goal in state.selectedGoals)
                  Chip(label: Text(goal)),
                TextButton(
                  onPressed: () => _editGoals(context, notifier, state.selectedGoals),
                  child: const Text('Bearbeiten'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSection(state: state, notifier: notifier),
          const SizedBox(height: 12),
          _LegalSection(),
          const SizedBox(height: 12),
          _FaqSection(),
        ],
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.profile});

  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              child: Text(profile.nickname.substring(0, 1).toUpperCase()),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.nickname, style: Theme.of(context).textTheme.titleLarge),
                Text(AppStrings.profileTitle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSection extends StatelessWidget {
  const _CardSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends HookConsumerWidget {
  const _SettingsSection({required this.state, required this.notifier});

  final DemoDataState state;
  final DemoDataNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = useState(state.profile.language);
    final units = useState(state.profile.units);
    final themeMode = useState(state.themeMode);

    return _CardSection(
      title: AppStrings.profileSettings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownMenu<String>(
            initialSelection: language.value,
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'Deutsch', label: 'Deutsch'),
              DropdownMenuEntry(value: 'Englisch', label: 'Englisch'),
            ],
            label: const Text(AppStrings.profileLanguage),
            onSelected: (value) {
              if (value == null) return;
              language.value = value;
              notifier.updateProfile(state.profile.copyWith(language: value));
            },
          ),
          const SizedBox(height: 12),
          DropdownMenu<String>(
            initialSelection: units.value,
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'Metrisch', label: 'Metrisch'),
              DropdownMenuEntry(value: 'Imperial', label: 'Imperial'),
            ],
            label: const Text(AppStrings.profileUnits),
            onSelected: (value) {
              if (value == null) return;
              units.value = value;
              notifier.updateProfile(state.profile.copyWith(units: value));
            },
          ),
          const SizedBox(height: 12),
          DropdownMenu<ThemeMode>(
            initialSelection: themeMode.value,
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: ThemeMode.system, label: 'System'),
              DropdownMenuEntry(value: ThemeMode.light, label: 'Hell'),
              DropdownMenuEntry(value: ThemeMode.dark, label: 'Dunkel'),
            ],
            label: const Text(AppStrings.profileTheme),
            onSelected: (value) {
              if (value == null) return;
              themeMode.value = value;
              notifier.setThemeMode(value);
            },
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text(AppStrings.profileNotifications),
            value: state.profile.prefersReminder,
            onChanged: (value) => notifier.updateProfile(state.profile.copyWith(prefersReminder: value)),
          ),
        ],
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _CardSection(
      title: AppStrings.profileLegal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(AppStrings.legalAbout),
          SizedBox(height: 8),
          Text(AppStrings.legalPrivacy),
          SizedBox(height: 8),
          Text(AppStrings.legalTerms),
        ],
      ),
    );
  }
}

class _FaqSection extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _CardSection(
      title: AppStrings.profileHelp,
      child: ExpansionPanelList.radio(
        children: [
          for (final entry in AppStrings.profileFaq.entries)
            ExpansionPanelRadio(
              value: entry.key,
              headerBuilder: (context, isExpanded) => ListTile(title: Text(entry.key)),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(entry.value),
              ),
            ),
        ],
      ),
    );
  }
}

void _editGoals(BuildContext context, dynamic notifier, List<String> selected) {
  showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      final current = [...selected];
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final goal in AppConstants.onboardingGoals)
                  FilterChip(
                    label: Text(goal),
                    selected: current.contains(goal),
                    onSelected: (value) {
                      if (value && current.length >= 3) return;
                      if (value) {
                        current.add(goal);
                      } else {
                        current.remove(goal);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                notifier.setOnboardingGoals(current);
                Navigator.of(context).pop();
              },
              child: const Text(AppStrings.profileSave),
            ),
          ],
        ),
      );
    },
  );
}
