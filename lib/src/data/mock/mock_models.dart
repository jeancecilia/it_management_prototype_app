import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';

class TrackingEntry extends Equatable {
  const TrackingEntry({
    required this.id,
    required this.category,
    required this.metrics,
    required this.timestamp,
    this.note,
    this.label,
    this.duration,
  });

  final String id;
  final TrackingCategory category;
  final Map<String, num> metrics;
  final DateTime timestamp;
  final String? note;
  final String? label;
  final Duration? duration;

  TrackingEntry copyWith({
    TrackingCategory? category,
    Map<String, num>? metrics,
    DateTime? timestamp,
    String? note,
    String? label,
    Duration? duration,
  }) {
    return TrackingEntry(
      id: id,
      category: category ?? this.category,
      metrics: metrics ?? this.metrics,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
      label: label ?? this.label,
      duration: duration ?? this.duration,
    );
  }

  @override
  List<Object?> get props => [id, category, metrics, timestamp, note, label, duration];
}

class RoutineModel extends Equatable {
  const RoutineModel({
    required this.id,
    required this.name,
    required this.description,
    required this.frequency,
    required this.durationMinutes,
    required this.steps,
    required this.reminder,
    required this.lastCompleted,
    required this.streak,
    this.isCustom = false,
    this.reminderEnabled = true,
    this.reminderDays = const ['Mo', 'Mi', 'Fr'],
    this.reminderTime,
    this.categoryTag,
  });

  final String id;
  final String name;
  final String description;
  final String frequency;
  final int durationMinutes;
  final List<String> steps;
  final String reminder;
  final DateTime lastCompleted;
  final int streak;
  final bool isCustom;
  final bool reminderEnabled;
  final List<String> reminderDays;
  final TimeOfDay? reminderTime;
  final String? categoryTag;

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        frequency,
        durationMinutes,
        steps,
        reminder,
        lastCompleted,
        streak,
        isCustom,
        reminderEnabled,
        reminderDays,
        reminderTime,
        categoryTag,
      ];

  RoutineModel copyWith({
    String? name,
    String? description,
    String? frequency,
    int? durationMinutes,
    List<String>? steps,
    String? reminder,
    DateTime? lastCompleted,
    int? streak,
    bool? isCustom,
    bool? reminderEnabled,
    List<String>? reminderDays,
    TimeOfDay? reminderTime,
    String? categoryTag,
  }) {
    return RoutineModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      steps: steps ?? this.steps,
      reminder: reminder ?? this.reminder,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      streak: streak ?? this.streak,
      isCustom: isCustom ?? this.isCustom,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDays: reminderDays ?? this.reminderDays,
      reminderTime: reminderTime ?? this.reminderTime,
      categoryTag: categoryTag ?? this.categoryTag,
    );
  }
}

class InsightModel extends Equatable {
  const InsightModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.highlight,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String highlight;

  @override
  List<Object?> get props => [id, title, description, icon, highlight];
}

class GoalModel extends Equatable {
  const GoalModel({
    required this.id,
    required this.label,
    required this.target,
    required this.progress,
    required this.unit,
  });

  final String id;
  final String label;
  final double target;
  final double progress;
  final String unit;

  double get completion => (progress / target).clamp(0, 1);

  @override
  List<Object?> get props => [id, label, target, progress, unit];
}

class UserProfileModel extends Equatable {
  const UserProfileModel({
    required this.nickname,
    required this.ageRange,
    required this.timezone,
    required this.language,
    required this.prefersReminder,
    required this.units,
    required this.demoMode,
  });

  final String nickname;
  final String ageRange;
  final String timezone;
  final String language;
  final bool prefersReminder;
  final String units;
  final bool demoMode;

  UserProfileModel copyWith({
    String? nickname,
    String? ageRange,
    String? timezone,
    String? language,
    bool? prefersReminder,
    String? units,
    bool? demoMode,
  }) {
    return UserProfileModel(
      nickname: nickname ?? this.nickname,
      ageRange: ageRange ?? this.ageRange,
      timezone: timezone ?? this.timezone,
      language: language ?? this.language,
      prefersReminder: prefersReminder ?? this.prefersReminder,
      units: units ?? this.units,
      demoMode: demoMode ?? this.demoMode,
    );
  }

  @override
  List<Object?> get props => [nickname, ageRange, timezone, language, prefersReminder, units, demoMode];
}

class CoachClientModel extends Equatable {
  const CoachClientModel({
    required this.id,
    required this.name,
    required this.focus,
    required this.status,
    required this.lastSync,
  });

  final String id;
  final String name;
  final String focus;
  final String status;
  final DateTime lastSync;

  @override
  List<Object?> get props => [id, name, focus, status, lastSync];
}

class CoachTaskModel extends Equatable {
  const CoachTaskModel({
    required this.id,
    required this.clientId,
    required this.title,
    required this.completed,
  });

  final String id;
  final String clientId;
  final String title;
  final bool completed;

  CoachTaskModel copyWith({bool? completed}) {
    return CoachTaskModel(
      id: id,
      clientId: clientId,
      title: title,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [id, clientId, title, completed];
}
