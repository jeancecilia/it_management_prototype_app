import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/data/mock/demo_data_generator.dart';
import 'package:it_management_prototype_app/src/data/mock/demo_data_state.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';

final demoDataProvider = StateNotifierProvider<DemoDataNotifier, DemoDataState>((ref) {
  return DemoDataNotifier();
});

class DemoDataNotifier extends StateNotifier<DemoDataState> {
  DemoDataNotifier()
      : super(
          DemoDataState(
            entries: DemoDataGenerator.generateEntries(),
            routines: DemoDataGenerator.routines(),
            insights: DemoDataGenerator.insights(),
            goals: DemoDataGenerator.goals(),
            profile: DemoDataGenerator.profile(),
            clients: DemoDataGenerator.clients(),
            tasks: DemoDataGenerator.tasks(),
            insightRange: InsightRange.week,
            themeMode: ThemeMode.system,
            onboardingCompleted: false,
            selectedGoals: const [],
            reminderPreference: AppConstants.reminderOptions.first,
            consentAccepted: false,
            reminderDays: const ['Mo', 'Mi', 'Fr'],
            remindersEnabled: true,
            reminderTime: const TimeOfDay(hour: 20, minute: 0),
            purposeAccepted: false,
          ),
        );

  void toggleThemeMode() {
    final nextMode = switch (state.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    state = state.copyWith(themeMode: nextMode);
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setInsightRange(InsightRange range) {
    state = state.copyWith(insightRange: range);
  }

  void addTrackingEntry({
    required TrackingCategory category,
    required Map<String, num> metrics,
    String? note,
  }) {
    final newEntry = TrackingEntry(
      id: '${category.name}-${DateTime.now().millisecondsSinceEpoch}',
      category: category,
      metrics: metrics,
      timestamp: DateTime.now(),
      note: note,
    );
    state = state.copyWith(entries: [newEntry, ...state.entries]);
  }

  void updateTrackingEntry(TrackingEntry entry) {
    state = state.copyWith(
      entries: state.entries.map((e) => e.id == entry.id ? entry : e).toList(),
    );
  }

  void deleteTrackingEntry(String entryId) {
    state = state.copyWith(entries: state.entries.where((e) => e.id != entryId).toList());
  }

  void setOnboardingGoals(List<String> goals) {
    state = state.copyWith(selectedGoals: goals);
  }

  void acceptPurpose(bool accepted) {
    state = state.copyWith(purposeAccepted: accepted);
  }

  void setReminderPreference(String value) {
    state = state.copyWith(reminderPreference: value);
  }

  void toggleReminders(bool enabled) {
    state = state.copyWith(remindersEnabled: enabled);
  }

  void setReminderDays(List<String> days) {
    state = state.copyWith(reminderDays: days);
  }

  void setReminderTime(TimeOfDay time) {
    state = state.copyWith(reminderTime: time);
  }

  void acceptConsent(bool accepted) {
    state = state.copyWith(consentAccepted: accepted);
  }

  void completeOnboarding() {
    state = state.copyWith(onboardingCompleted: true);
  }

  void resetDemoData() {
    state = DemoDataState(
      entries: DemoDataGenerator.generateEntries(),
      routines: DemoDataGenerator.routines(),
      insights: DemoDataGenerator.insights(),
      goals: DemoDataGenerator.goals(),
      profile: state.profile,
      clients: DemoDataGenerator.clients(),
      tasks: DemoDataGenerator.tasks(),
      insightRange: state.insightRange,
      themeMode: state.themeMode,
      onboardingCompleted: state.onboardingCompleted,
      selectedGoals: state.selectedGoals,
      reminderPreference: state.reminderPreference,
      consentAccepted: state.consentAccepted,
      reminderDays: state.reminderDays,
      remindersEnabled: state.remindersEnabled,
      reminderTime: state.reminderTime,
      purposeAccepted: state.purposeAccepted,
    );
  }

  void updateProfile(UserProfileModel profile) {
    state = state.copyWith(profile: profile);
  }

  void toggleDemoMode(bool enabled) {
    state = state.copyWith(profile: state.profile.copyWith(demoMode: enabled));
  }

  void setConsentAndComplete(bool consented) {
    state = state.copyWith(consentAccepted: consented, onboardingCompleted: consented);
  }

  void completeRoutine(String routineId) {
    final updatedRoutines = state.routines
        .map(
          (routine) => routine.id == routineId
              ? routine.copyWith(lastCompleted: DateTime.now(), streak: routine.streak + 1)
              : routine,
        )
        .toList();

    state = state.copyWith(routines: updatedRoutines);
  }

  void toggleTask(String taskId) {
    state = state.copyWith(
      tasks: state.tasks
          .map(
            (task) => task.id == taskId ? task.copyWith(completed: !task.completed) : task,
          )
          .toList(),
    );
  }

  void upsertRoutine(RoutineModel routine) {
    final routines = [...state.routines];
    final index = routines.indexWhere((r) => r.id == routine.id);
    if (index >= 0) {
      routines[index] = routine;
    } else {
      routines.add(routine);
    }
    state = state.copyWith(routines: routines);
  }
}
