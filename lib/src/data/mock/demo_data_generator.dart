import 'dart:math';

import 'package:flutter/material.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';

class DemoDataGenerator {
  const DemoDataGenerator._();

  static final _random = Random();

  static List<TrackingEntry> generateEntries({int days = 30}) {
    final now = DateTime.now();
    final entries = <TrackingEntry>[];
    final categories = TrackingCategory.values;

    for (var dayOffset = 0; dayOffset < days; dayOffset++) {
      final date = now.subtract(Duration(days: dayOffset));
      for (final category in categories) {
        entries.add(
          TrackingEntry(
            id: '${category.name}-$dayOffset',
            category: category,
            metrics: _metricsForCategory(category),
            timestamp: date,
            note: _noteForCategory(category),
          ),
        );
      }
    }

    return entries;
  }

  static Map<String, num> _metricsForCategory(TrackingCategory category) {
    switch (category) {
      case TrackingCategory.activity:
        return {
          'minutes': 20 + _random.nextInt(40),
          'intensity': 1 + _random.nextInt(3),
        };
      case TrackingCategory.sleep:
        return {
          'hours': 5 + _random.nextInt(4),
          'quality': 60 + _random.nextInt(30),
        };
      case TrackingCategory.nutrition:
        return {
          'meals': 2 + _random.nextInt(2),
          'hydration': 6 + _random.nextInt(4),
        };
      case TrackingCategory.wellbeing:
        return {
          'mood': 2 + _random.nextInt(3),
          'stress': 1 + _random.nextInt(3),
        };
    }
  }

  static String? _noteForCategory(TrackingCategory category) {
    switch (category) {
      case TrackingCategory.activity:
        return 'Walk & micro strength';
      case TrackingCategory.sleep:
        return 'Late coffee impacted onset';
      case TrackingCategory.nutrition:
        return 'Plant-forward meals';
      case TrackingCategory.wellbeing:
        return 'Breathwork + journaling';
    }
  }

  static List<RoutineModel> routines() {
    return [
      RoutineModel(
        id: 'routine-morning-reset',
        name: 'Morning Reset',
        description: 'Hydration, daylight, mobility',
        frequency: 'Täglich',
        durationMinutes: 20,
        steps: ['500 ml Wasser', '5-min Atemübung', '10-min Mobility'],
        reminder: '07:00',
        lastCompleted: DateTime.now().subtract(const Duration(hours: 3)),
        streak: 5,
      ),
      RoutineModel(
        id: 'routine-evening-release',
        name: 'Evening Release',
        description: 'Digital sunset & reflection',
        frequency: '5x pro Woche',
        durationMinutes: 30,
        steps: ['Geräte aus', 'Journaling', 'Stretch'],
        reminder: '21:00',
        lastCompleted: DateTime.now().subtract(const Duration(days: 1)),
        streak: 3,
      ),
    ];
  }

  static List<InsightModel> insights() {
    return [
      InsightModel(
        id: 'insight-activity-sleep',
        title: 'Aktivität ↔ Schlaf',
        description: 'An Tagen mit moderater Bewegung (+30min) ist die Schlafqualität +12%.',
        icon: Icons.monitor_heart_outlined,
        highlight: '+12 % Schlafqualität',
      ),
      InsightModel(
        id: 'insight-wellbeing-hydration',
        title: 'Hydration Boost',
        description: 'Bei 2 L Wasser liegt dein Wohlbefinden 18 % höher.',
        icon: Icons.water_drop_outlined,
        highlight: '+18 % Stimmung',
      ),
    ];
  }

  static List<GoalModel> goals() {
    return [
      GoalModel(
        id: 'goal-steps',
        label: 'Bewegungsminuten / Woche',
        target: 210,
        progress: 160,
        unit: 'min',
      ),
      GoalModel(
        id: 'goal-sleep',
        label: 'Durchschnittlicher Schlaf',
        target: 8,
        progress: 7.2,
        unit: 'h',
      ),
    ];
  }

  static UserProfileModel profile() {
    return UserProfileModel(
      nickname: 'Ava',
      ageRange: '30-39',
      timezone: 'UTC+07',
      language: 'Deutsch',
      prefersReminder: true,
      units: 'Metrisch',
      demoMode: true,
    );
  }

  static List<CoachClientModel> clients() {
    return [
      CoachClientModel(
        id: 'client-01',
        name: 'Noah S.',
        focus: 'Schlaf & Stress',
        status: 'Aktiv',
        lastSync: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      CoachClientModel(
        id: 'client-02',
        name: 'Mia L.',
        focus: 'Metabolische Gesundheit',
        status: 'Check-in offen',
        lastSync: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      ),
    ];
  }

  static List<CoachTaskModel> tasks() {
    return [
      CoachTaskModel(
        id: 'task-01',
        clientId: 'client-02',
        title: 'Review Schlaftrend',
        completed: false,
      ),
      CoachTaskModel(
        id: 'task-02',
        clientId: 'client-01',
        title: 'Routine-Update vorschlagen',
        completed: true,
      ),
    ];
  }
}
