/// Centralized copy to keep UI strings i18n-ready.
/// In a production app, these would be swapped based on locale.
class AppStrings {
  const AppStrings._();

  // Generic
  static const disclaimerShort = 'Kein Ersatz für medizinische Beratung.';
  static const demoMode = 'Demo-Modus';
  static const loading = 'Lädt…';
  static const emptyState = 'Noch keine Inhalte';
  static const retry = 'Erneut versuchen';

  // Splash
  static const splashTitle = 'Longevity Compass';
  static const initializing = 'Initialisierung läuft';

  // Onboarding
  static const onboardingWelcomeTitle = 'Reflektiere deine Routinen';
  static const onboardingWelcomeBullets = <String>[
    'Tracke neutrale Lifestyle-Daten',
    'Baue Konsistenz mit Routinen auf',
    'Erkenne Trends ohne Diagnosen',
  ];
  static const onboardingSkip = 'Überspringen';
  static const onboardingNext = 'Weiter';
  static const onboardingUnderstand = 'Ich habe verstanden';
  static const onboardingGoalsTitle = 'Welche Ziele verfolgst du?';
  static const onboardingGoalsHint = 'Empfehlung: max. 3 Ziele gleichzeitig';
  static const onboardingGoalsCounter = '%d/3 gewählt';
  static const onboardingReminderTitle = 'Individuelle Erinnerungen';
  static const onboardingReminderToggle = 'Erinnerungen aktivieren';
  static const onboardingReminderTime = 'Tägliche Erinnerung';
  static const onboardingReminderDays = 'Wochentage';
  static const onboardingFinish = 'Fertig';

  // Dashboard
  static const dashboardGreeting = 'Hallo';
  static const dashboardToday = 'Heute';
  static const dashboardGoalsCta = 'Ziele bearbeiten';
  static const dashboardQuickAdd = 'Eintrag hinzufügen';
  static const dashboardQuickRoutine = 'Routine starten';
  static const dashboardQuickGoal = 'Ziele ansehen';
  static const dashboardTrendCta = 'Mehr Insights';
  static const dashboardEmpty = 'Schließe zuerst das Onboarding ab, um Ziele zu setzen.';
  static const goalsSummaryTitle = 'Ziele';
  static const statusCardNoEntry = 'Keine Einträge';
  static const statusCardLastEntry = 'Letzter Eintrag';

  // Tracking
  static const trackingTitle = 'Tracking';
  static const trackingAddEntry = 'Eintrag hinzufügen';
  static const trackingCategoriesTitle = 'Kategorien';
  static const trackingEmpty = 'Noch keine Einträge';
  static const trackingAddFirst = 'Ersten Eintrag hinzufügen';
  static const trackingFilterRange = 'Zeitraum';
  static const trackingSortNewest = 'Neueste zuerst';
  static const trackingNotes = 'Notiz';
  static const trackingFormSave = 'Speichern';
  static const trackingFormCancel = 'Abbrechen';
  static const trackingFormRequired = 'Pflichtfeld';
  static const trackingFormNumber = 'Bitte Zahl eingeben';
  static const trackingFormRange = 'Außerhalb des erlaubten Bereichs';
  static const trackingDeleteConfirm = 'Eintrag wirklich löschen?';
  static const trackingDelete = 'Löschen';
  static const trackingEdit = 'Bearbeiten';

  // Routines
  static const routinesTitle = 'Routinen';
  static const routinesSegmentRecommended = 'Empfohlen';
  static const routinesSegmentMine = 'Meine';
  static const routinesEmpty = 'Noch keine eigenen Routinen';
  static const routinesCreate = 'Routine erstellen';
  static const routinesStart = 'Starten';
  static const routinesDetails = 'Details';
  static const routinesPlan = 'Plan';
  static const routinesSteps = 'Schritte';
  static const routinesLastRun = 'Letzter Durchlauf';
  static const routinesRunComplete = 'Routine abgeschlossen';
  static const routinesRunDone = 'Fertig';

  // Insights
  static const insightsTitle = 'Insights';
  static const insightsRange = 'Zeitraum';
  static const insightsDetails = 'Details';
  static const insightsLearnMore = 'Mehr erfahren';
  static const insightsEmpty = 'Noch keine Insights im Demo-Modus';
  static const insightsNextStep = 'Nächster Schritt';

  // Profile
  static const profileTitle = 'Profil';
  static const profileGoals = 'Ziele';
  static const profileSettings = 'Einstellungen';
  static const profileLegal = 'Info & Recht';
  static const profileHelp = 'Hilfe & FAQ';
  static const profileLanguage = 'Sprache';
  static const profileUnits = 'Einheiten';
  static const profileTheme = 'Theme';
  static const profileAccessibility = 'Schriftgröße';
  static const profileNotifications = 'Benachrichtigungen';
  static const profileReset = 'Zurücksetzen';
  static const profileSave = 'Speichern';
  static const profileFaq = <String, String>{
    'Brauche ich ein Konto?': 'Für den Demo-Modus nicht. Lokale Speicherung genügt.',
    'Wer sieht meine Daten?': 'Standardmäßig bleiben sie lokal auf deinem Gerät.',
    'Wie ändere ich Ziele?': 'Über Profil > Ziele kannst du jederzeit anpassen.',
    'Kann ich Daten exportieren?': 'Ja, über Tracking > Export-UI.',
    'Funktioniert die App offline?': 'Ja, alle Daten werden lokal simuliert.',
  };
  static const profileContact = 'Kontakt aufnehmen';

  // Legal
  static const legalAbout = 'Longevity Compass ist ein UI-Prototyp für Lifestyle-Reflexion.';
  static const legalPrivacy = 'Platzhaltertext Datenschutz. Beschreibe hier, wie Daten lokal bleiben.';
  static const legalTerms = 'Platzhaltertext Nutzungsbedingungen. Keine medizinischen Aussagen.';
}
