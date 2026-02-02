/// Application-wide constants, enums, and placeholder copy for the
/// longevity lifestyle experience.
class AppConstants {
  const AppConstants._();

  static const appName = 'Longevity Compass';
  static const neutralDisclaimer =
      'Diese Anwendung ersetzt keine professionelle medizinische Beratung. '
      'Bitte konsultiere bei gesundheitlichen Fragen immer Fachpersonal.';

  static const consentPlaceholder =
      'Durch die Nutzung erklärst du dich mit der lokalen Speicherung deiner '
      'Lifestyle-Daten und deren Verwendung zur Visualisierung einverstanden.';

  static const onboardingGoals = <String>[
    'Besser schlafen',
    'Mehr Energie',
    'Mehr Bewegung',
    'Stress reduzieren',
    'Routine aufbauen',
    'Ernährung strukturieren',
  ];

  static const reminderOptions = <String>[
    'Morgens (07:00)',
    'Mittags (12:00)',
    'Abends (20:00)',
    'Nur wöchentliche Check-ins',
  ];

  static const trackingCategories = <TrackingCategory, String>{
    TrackingCategory.activity: 'Aktivität',
    TrackingCategory.sleep: 'Schlaf',
    TrackingCategory.nutrition: 'Ernährung',
    TrackingCategory.wellbeing: 'Wohlbefinden',
  };

  static const dashboardAreas = <String>[
    'Aktivität',
    'Schlaf',
    'Ernährung',
    'Wohlbefinden',
    'Routinen',
  ];

  static const todaySummaryPills = <String>[
    'Hydration check',
    '10-min Breathwork',
    'Stretch reminder',
  ];

  static const profileTimezones = <String>[
    'UTC',
    'UTC-08',
    'UTC-05',
    'UTC+01',
    'UTC+07',
    'UTC+10',
  ];

  static const weekdays = <String>['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
}

/// Primary categories supported in the tracking experience.
enum TrackingCategory { activity, sleep, nutrition, wellbeing }

/// Available insight ranges.
enum InsightRange { week, month, quarter }
