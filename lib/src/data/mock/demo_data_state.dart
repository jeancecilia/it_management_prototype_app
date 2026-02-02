import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';

class DemoDataState extends Equatable {
  const DemoDataState({
    required this.entries,
    required this.routines,
    required this.insights,
    required this.goals,
    required this.profile,
    required this.clients,
    required this.tasks,
    required this.insightRange,
    required this.themeMode,
    required this.onboardingCompleted,
    required this.selectedGoals,
    required this.reminderPreference,
    required this.consentAccepted,
    required this.reminderDays,
    required this.remindersEnabled,
    required this.reminderTime,
    required this.purposeAccepted,
  });

  final List<TrackingEntry> entries;
  final List<RoutineModel> routines;
  final List<InsightModel> insights;
  final List<GoalModel> goals;
  final UserProfileModel profile;
  final List<CoachClientModel> clients;
  final List<CoachTaskModel> tasks;
  final InsightRange insightRange;
  final ThemeMode themeMode;
  final bool onboardingCompleted;
  final List<String> selectedGoals;
  final String reminderPreference;
  final bool consentAccepted;
  final List<String> reminderDays;
  final bool remindersEnabled;
  final TimeOfDay reminderTime;
  final bool purposeAccepted;

  DemoDataState copyWith({
    List<TrackingEntry>? entries,
    List<RoutineModel>? routines,
    List<InsightModel>? insights,
    List<GoalModel>? goals,
    UserProfileModel? profile,
    List<CoachClientModel>? clients,
    List<CoachTaskModel>? tasks,
    InsightRange? insightRange,
    ThemeMode? themeMode,
    bool? onboardingCompleted,
    List<String>? selectedGoals,
    String? reminderPreference,
    bool? consentAccepted,
    List<String>? reminderDays,
    bool? remindersEnabled,
    TimeOfDay? reminderTime,
    bool? purposeAccepted,
  }) {
    return DemoDataState(
      entries: entries ?? this.entries,
      routines: routines ?? this.routines,
      insights: insights ?? this.insights,
      goals: goals ?? this.goals,
      profile: profile ?? this.profile,
      clients: clients ?? this.clients,
      tasks: tasks ?? this.tasks,
      insightRange: insightRange ?? this.insightRange,
      themeMode: themeMode ?? this.themeMode,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      reminderPreference: reminderPreference ?? this.reminderPreference,
      consentAccepted: consentAccepted ?? this.consentAccepted,
      reminderDays: reminderDays ?? this.reminderDays,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      purposeAccepted: purposeAccepted ?? this.purposeAccepted,
    );
  }

  @override
  List<Object?> get props => [
        entries,
        routines,
        insights,
        goals,
        profile,
        clients,
        tasks,
        insightRange,
        themeMode,
        onboardingCompleted,
        selectedGoals,
        reminderPreference,
        consentAccepted,
        reminderDays,
        remindersEnabled,
        reminderTime,
        purposeAccepted,
      ];
}
