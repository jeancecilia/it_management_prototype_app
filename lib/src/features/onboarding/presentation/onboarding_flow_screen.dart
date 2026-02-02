import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/constants/app_strings.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';

/// Multi-step onboarding flow covering welcome, purpose, goals, reminders and consent.
class OnboardingFlowScreen extends HookConsumerWidget {
  const OnboardingFlowScreen({super.key});

  static const _pageCount = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageController = usePageController();
    final currentPage = useState(0);
    final state = ref.watch(demoDataProvider);
    final notifier = ref.read(demoDataProvider.notifier);

    void goTo(int index) {
      currentPage.value = index;
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    }

    void finish() {
      notifier.completeOnboarding();
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (currentPage.value + 1) / _pageCount,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Schritt ${currentPage.value + 1}/$_pageCount'),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: finish,
                  child: Text(AppStrings.onboardingSkip),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _WelcomeStep(onContinue: () => goTo(1)),
                    _PurposeStep(
                      accepted: state.purposeAccepted,
                      onAccept: notifier.acceptPurpose,
                      onNext: () => goTo(2),
                    ),
                    _GoalStep(
                      selected: state.selectedGoals,
                      onToggle: (goal) {
                        final updated = [...state.selectedGoals];
                        if (updated.contains(goal)) {
                          updated.remove(goal);
                        } else if (updated.length < 3) {
                          updated.add(goal);
                        }
                        notifier.setOnboardingGoals(updated);
                      },
                      onNext: () => goTo(3),
                      onBack: () => goTo(1),
                    ),
                    _ReminderStep(
                      selected: state.reminderPreference,
                      optIn: state.remindersEnabled,
                      selectedDays: state.reminderDays,
                      reminderTime: state.reminderTime,
                      onSelect: notifier.setReminderPreference,
                      onToggleOptIn: notifier.toggleReminders,
                      onDayToggle: notifier.setReminderDays,
                      onTimeChanged: notifier.setReminderTime,
                      onNext: () => goTo(4),
                      onBack: () => goTo(2),
                    ),
                    _ConsentStep(
                      accepted: state.consentAccepted,
                      onAccept: notifier.acceptConsent,
                      onStart: finish,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.onboardingWelcomeTitle, style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...AppStrings.onboardingWelcomeBullets.map(
          (bullet) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(bullet),
            ),
          ),
        ),
        const Spacer(),
        FilledButton(
          onPressed: onContinue,
          child: const Text(AppStrings.onboardingNext),
        ),
        const SizedBox(height: 16),
        Text(AppStrings.disclaimerShort, style: textTheme.bodySmall),
      ],
    );
  }
}

class _PurposeStep extends StatelessWidget {
  const _PurposeStep({required this.accepted, required this.onAccept, required this.onNext});

  final bool accepted;
  final ValueChanged<bool> onAccept;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hinweis & Nutzung', style: textTheme.headlineMedium),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: const [
                  Text('• Selbstreflexion statt Diagnose'),
                  SizedBox(height: 8),
                  Text('• Daten bleiben lokal, kein Cloud-Zwang'),
                  SizedBox(height: 8),
                  Text('• ${AppStrings.disclaimerShort}'),
                  SizedBox(height: 8),
                  Text('• Du kontrollierst Erinnerungen und Demo-Modus'),
                ],
              ),
            ),
          ),
        ),
        CheckboxListTile(
          value: accepted,
          onChanged: (value) => onAccept(value ?? false),
          title: const Text(AppStrings.onboardingUnderstand),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        FilledButton(
          onPressed: accepted ? onNext : null,
          child: const Text(AppStrings.onboardingNext),
        ),
      ],
    );
  }
}

class _GoalStep extends StatelessWidget {
  const _GoalStep({
    required this.selected,
    required this.onToggle,
    required this.onNext,
    required this.onBack,
  });

  final List<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final remaining = 3 - selected.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.onboardingGoalsTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(AppStrings.onboardingGoalsHint),
        const SizedBox(height: 12),
        Text(AppStrings.onboardingGoalsCounter.replaceFirst('%d', selected.length.toString())),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final goal in AppConstants.onboardingGoals)
              FilterChip(
                label: Text(goal),
                selected: selected.contains(goal),
                onSelected: (_) => onToggle(goal),
              ),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            TextButton(onPressed: onBack, child: const Text('Zurück')),
            const Spacer(),
            FilledButton(
              onPressed: selected.isEmpty ? null : onNext,
              child: Text(selected.isEmpty ? 'Ziel wählen' : AppStrings.onboardingNext),
            ),
          ],
        ),
        if (remaining == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Maximal 3 Ziele aktiv. Entferne eines, um ein neues zu wählen.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orange)),
          ),
      ],
    );
  }
}

class _ReminderStep extends StatelessWidget {
  const _ReminderStep({
    required this.selected,
    required this.optIn,
    required this.selectedDays,
    required this.reminderTime,
    required this.onSelect,
    required this.onToggleOptIn,
    required this.onDayToggle,
    required this.onTimeChanged,
    required this.onNext,
    required this.onBack,
  });

  final String selected;
  final bool optIn;
  final List<String> selectedDays;
  final TimeOfDay reminderTime;
  final ValueChanged<String> onSelect;
  final ValueChanged<bool> onToggleOptIn;
  final ValueChanged<List<String>> onDayToggle;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.onboardingReminderTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text(AppStrings.onboardingReminderToggle),
          value: optIn,
          onChanged: onToggleOptIn,
        ),
        if (optIn) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(AppStrings.onboardingReminderTime),
            subtitle: Text(reminderTime.format(context)),
            trailing: IconButton(
              icon: const Icon(Icons.schedule),
              onPressed: () async {
                final picked = await showTimePicker(context: context, initialTime: reminderTime);
                if (picked != null) {
                  onTimeChanged(picked);
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(AppStrings.onboardingReminderDays, style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: [
              for (final day in AppConstants.weekdays)
                ChoiceChip(
                  label: Text(day),
                  selected: selectedDays.contains(day),
                  onSelected: (value) {
                    final next = [...selectedDays];
                    if (value) {
                      next.add(day);
                    } else {
                      next.remove(day);
                    }
                    onDayToggle(next);
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final option in AppConstants.reminderOptions)
                    ChoiceChip(
                      label: Text(option),
                      selected: selected == option,
                      onSelected: (_) => onSelect(option),
                    ),
                ],
              ),
            ),
          ),
        ]
        else ...[
          Expanded(
            child: Center(
              child: Text('Du kannst Erinnerungen jederzeit im Profil aktivieren.'),
            ),
          ),
        ],
        Row(
          children: [
            TextButton(onPressed: onBack, child: const Text('Zurück')),
            const Spacer(),
            FilledButton(onPressed: onNext, child: const Text(AppStrings.onboardingFinish)),
          ],
        ),
      ],
    );
  }
}

class _ConsentStep extends StatelessWidget {
  const _ConsentStep({
    required this.accepted,
    required this.onAccept,
    required this.onStart,
  });

  final bool accepted;
  final ValueChanged<bool> onAccept;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Consent & Start', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(AppConstants.consentPlaceholder),
          ),
        ),
        CheckboxListTile(
          value: accepted,
          onChanged: (value) => onAccept(value ?? false),
          title: const Text('Ich bestätige die lokale Speicherung meiner Eingaben.'),
        ),
        const Spacer(),
        FilledButton(
          onPressed: accepted ? onStart : null,
          child: const Text('Dashboard öffnen'),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
