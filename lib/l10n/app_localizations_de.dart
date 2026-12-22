// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navHome => 'Start';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navStats => 'Übersicht';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get clear => 'Leeren';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get save => 'Speichern';

  @override
  String get add => 'Hinzufügen';

  @override
  String get all => 'Alle';

  @override
  String genericError(String error) {
    return 'Ein Fehler ist aufgetreten: $error';
  }

  @override
  String get importTitle => 'Aus Kontoauszug';

  @override
  String get searchSubscriptions => 'Abos suchen';

  @override
  String get noSubscriptions => 'Noch keine Abos';

  @override
  String get noSubscriptionsHint =>
      'Füge dein erstes Abo über die Schaltfläche unten rechts hinzu.';

  @override
  String get quickAddTemplate => 'Schnell aus Vorlage hinzufügen';

  @override
  String get bulkAddStatement => 'Mehrere aus PDF-Auszug hinzufügen';

  @override
  String get noResults => 'Keine Ergebnisse gefunden';

  @override
  String get addSubscription => 'Abo hinzufügen';

  @override
  String pausedCount(int count) {
    return 'Pausiert ($count)';
  }

  @override
  String get groupThisWeek => 'Diese Woche';

  @override
  String get groupThisMonth => 'Diesen Monat';

  @override
  String get groupLater => 'Später';

  @override
  String get monthlyTotal => 'Monatlich gesamt';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Abos',
      one: '$count aktives Abo',
    );
    return '$_temp0';
  }

  @override
  String inTrialCount(int count) {
    return '$count im Probeabo';
  }

  @override
  String variableCount(int count) {
    return '$count variabel';
  }

  @override
  String nextPayment(String when) {
    return 'Nächste: $when';
  }

  @override
  String get today => 'Heute';

  @override
  String get tomorrow => 'Morgen';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get trialEndsToday => 'Probeabo endet heute';

  @override
  String get trialEndsTomorrow => 'Probeabo endet morgen';

  @override
  String trialEndsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Probeabo endet in $count Tagen',
      one: 'Probeabo endet in $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get variableAmount => 'Betrag variabel';

  @override
  String get paused => 'Pausiert';

  @override
  String get priceIncreased => 'Teurer';

  @override
  String get priceDecreased => 'Günstiger';

  @override
  String get deleteTitle => 'Abo löschen?';

  @override
  String deleteBody(String name) {
    return '„$name“ wird endgültig gelöscht.';
  }

  @override
  String get periodWeekly => 'Wöchentlich';

  @override
  String get periodMonthly => 'Monatlich';

  @override
  String get periodYearly => 'Jährlich';

  @override
  String get catEntertainment => 'Unterhaltung';

  @override
  String get catMusic => 'Musik';

  @override
  String get catSoftware => 'Software';

  @override
  String get catBills => 'Rechnungen';

  @override
  String get catEducation => 'Bildung';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get editSubscription => 'Abo bearbeiten';

  @override
  String get newSubscription => 'Neues Abo';

  @override
  String get changeImage => 'Bild ändern';

  @override
  String get scanning => 'Wird gescannt';

  @override
  String get scanBill => 'Rechnung scannen';

  @override
  String get pickTemplate => 'Vorlage wählen';

  @override
  String get sectionSubscription => 'Abo';

  @override
  String get sectionPayment => 'Zahlung';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldNameHint => 'Netflix, Spotify, Miete...';

  @override
  String get fieldNameRequired => 'Gib einen Namen ein';

  @override
  String get fieldWebsite => 'Website';

  @override
  String get fieldWebsiteHint => 'beispiel.de';

  @override
  String get fieldWebsiteHelper =>
      'Das Logo wird über diese Seite gesucht (optional)';

  @override
  String get fieldVariable => 'Betrag ändert sich monatlich';

  @override
  String get fieldAmount => 'Betrag';

  @override
  String get fieldAmountInvalid => 'Gib einen gültigen Betrag ein';

  @override
  String get fieldCurrency => 'Währung';

  @override
  String get fieldCategory => 'Kategorie';

  @override
  String get fieldStartDate => 'Startdatum';

  @override
  String get fieldTrialEnd => 'Ende des Probeabos (optional)';

  @override
  String get noTrial => 'Kein Probeabo';

  @override
  String get removeTrial => 'Probeabo entfernen';

  @override
  String get tracking => 'Wird verfolgt';

  @override
  String get trackingOn => 'In Summe, Kalender und Mitteilungen enthalten';

  @override
  String get trackingOff =>
      'Pausiert: nicht in Summe, Kalender und Mitteilungen';

  @override
  String get priceHistory => 'Preisverlauf';

  @override
  String get logoConsentTitle => 'Logo suchen?';

  @override
  String get logoConsentBody =>
      'Logos für Dienste, die nicht in der Liste stehen, im Internet suchen?';

  @override
  String get pickFromGallery => 'Aus Galerie wählen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get removePhotoHint =>
      'Stattdessen wird das Logo oder der Anfangsbuchstabe angezeigt';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galerie';

  @override
  String get scanNothing => 'Keine Angaben auf der Rechnung gefunden';

  @override
  String get scanCheck => 'Bitte prüfe die Angaben';

  @override
  String get saveFailed => 'Speichern fehlgeschlagen. Versuche es erneut.';

  @override
  String get deleteFailed => 'Löschen fehlgeschlagen. Versuche es erneut.';

  @override
  String get searchTemplates => 'Dienst suchen (Netflix, Spotify...)';

  @override
  String get noTemplates => 'Keine passende Vorlage';

  @override
  String get country => 'Land';

  @override
  String get allCountries => 'Alle Länder';

  @override
  String get countryTr => 'Türkei';

  @override
  String get countryUs => 'USA';

  @override
  String get countryUk => 'Vereinigtes Königreich';

  @override
  String get countryDe => 'Deutschland';

  @override
  String get countryEs => 'Spanien';

  @override
  String get countryFr => 'Frankreich';

  @override
  String get billElectricity => 'Stromrechnung';

  @override
  String get billGas => 'Gasrechnung';

  @override
  String get billWater => 'Wasserrechnung';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get noPayments => 'Keine Zahlungen';

  @override
  String get noPaymentsOnDay => 'Keine Zahlungen an diesem Tag';

  @override
  String get statsEmpty => 'Füge ein Abo hinzu, um die Übersicht zu sehen';

  @override
  String get monthlySpending => 'Monatliche Ausgaben';

  @override
  String yearlyAmount(String amount) {
    return '$amount pro Jahr';
  }

  @override
  String get statsAllInTrial =>
      'Abos in dieser Währung sind im Probezeitraum. Zahlungen erscheinen hier, sobald er endet.';

  @override
  String get statsByCategory => 'Monatlich nach Kategorie';

  @override
  String get statsFootnote =>
      'Wöchentliche und jährliche Abos werden auf den Monat umgerechnet. Ein Jahr zählt 52 Wochen.';

  @override
  String get statsPriceChanges => 'Preisänderungen der letzten 12 Monate';

  @override
  String get settingsNotifications => 'Mitteilungen';

  @override
  String get settingsReminder => 'Zeitpunkt der Erinnerung';

  @override
  String get settingsReminderHint =>
      'Wie lange vor dem Zahlungstag du um 9:00 Uhr erinnert wirst.';

  @override
  String get sameDay => 'Am Tag';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonthlySummary => 'Monatsübersicht';

  @override
  String get settingsMonthlySummaryHint =>
      'Am 1. jedes Monats um 9:00 Uhr die Zahlungsübersicht senden';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get systemLanguage => 'Systemsprache';

  @override
  String get settingsLogos => 'Logos';

  @override
  String get settingsLogoLookup => 'Logos im Internet suchen';

  @override
  String get settingsLogoLookupHint =>
      'Logos für nicht gelistete Dienste werden heruntergeladen';

  @override
  String get settingsSecurity => 'Sicherheit';

  @override
  String get settingsBiometric => 'Biometrische Sperre';

  @override
  String get settingsBiometricHint =>
      'App mit Fingerabdruck, Gesicht oder Displaysperre schützen';

  @override
  String get settingsDeveloper => 'Entwickler';

  @override
  String get sendTestNotification => 'Testmitteilung senden';

  @override
  String get biometricUnavailable =>
      'Auf diesem Gerät ist keine biometrische Sperre oder Displaysperre eingerichtet.';

  @override
  String get biometricNotSetUp =>
      'Auf deinem Handy ist kein Fingerabdruck, Gesicht oder Displaysperre eingerichtet. Richte dies zuerst in den Handy-Einstellungen ein.';

  @override
  String get biometricLockedOut =>
      'Zu viele Fehlversuche. Warte kurz und versuche es erneut.';

  @override
  String get biometricFailed =>
      'Bestätigung fehlgeschlagen. Versuche es erneut.';

  @override
  String get biometricEnableReason =>
      'Bestätige, um die biometrische Sperre einzuschalten';

  @override
  String get biometricDisableReason =>
      'Bestätige, um die biometrische Sperre auszuschalten';

  @override
  String get unlockReason => 'Bestätige, um WhenApp zu entsperren';

  @override
  String get lockedTitle => 'WhenApp ist gesperrt';

  @override
  String get lockedBody =>
      'Bestätige mit Fingerabdruck, Gesicht oder Displaysperre, um fortzufahren.';

  @override
  String get unlock => 'Entsperren';

  @override
  String get pickAnotherPdf => 'Andere PDF wählen';

  @override
  String get readingStatement => 'Kontoauszug wird gelesen...';

  @override
  String foundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abos gefunden',
      one: '$count Abo gefunden',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get alreadyAdded => 'Bereits hinzugefügt';

  @override
  String get addSelected => 'Ausgewählte hinzufügen';

  @override
  String get importHeading => 'Finde Abos in deiner Kreditkartenabrechnung';

  @override
  String get importBody =>
      'Wähle deinen Kontoauszug als PDF. Er wird nur auf deinem Gerät gelesen, nicht gespeichert und nicht ins Internet gesendet. Funktioniert am besten mit Auszügen türkischer Banken.';

  @override
  String get pickPdf => 'PDF-Auszug wählen';

  @override
  String get importEmptyTitle => 'Kein bekanntes Abo im Auszug gefunden';

  @override
  String get importEmptyBody =>
      'Enthält die PDF nur ein gescanntes Bild, ist der Text eventuell nicht lesbar. Versuche die digitale PDF deiner Bank.';

  @override
  String get pdfUnreadable =>
      'PDF konnte nicht gelesen werden. Versuche eine andere Datei.';

  @override
  String get pdfLocked => 'PDF ist passwortgeschützt';

  @override
  String get pdfWrongPassword => 'Falsches Passwort. Versuche es erneut.';

  @override
  String get pdfEnterPassword =>
      'Gib das PDF-Passwort ein, um den Auszug zu öffnen.';

  @override
  String get pdfPassword => 'PDF-Passwort';

  @override
  String get open => 'Öffnen';

  @override
  String notifTitle(String label, String name) {
    return '$label: $name';
  }

  @override
  String get notifDueToday => 'Zahlung heute fällig';

  @override
  String get notifDueTomorrow => 'Zahlung morgen fällig';

  @override
  String notifDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zahlung in $count Tagen fällig',
      one: 'Zahlung in $count Tag fällig',
    );
    return '$_temp0';
  }

  @override
  String get notifBillDay => 'Rechnungstag';

  @override
  String notifTrialBody(String amount) {
    return 'Ohne Kündigung zahlst du danach $amount.';
  }

  @override
  String get notifTrialBodyVariable => 'Ohne Kündigung beginnt die Zahlung.';

  @override
  String notifMonthTitle(String month) {
    return 'Übersicht $month';
  }

  @override
  String notifMonthVariable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diesen Monat sind $count variable Rechnungen fällig.',
      one: 'Diesen Monat ist $count variable Rechnung fällig.',
    );
    return '$_temp0';
  }

  @override
  String notifMonthFixed(int count, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zahlungen diesen Monat: $amounts',
      one: '$count Zahlung diesen Monat: $amounts',
    );
    return '$_temp0';
  }

  @override
  String notifMonthExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count variable Rechnungen',
      one: '+$count variable Rechnung',
    );
    return '$_temp0';
  }

  @override
  String notifMonthDiff(String amount) {
    return '$amount zum Vormonat';
  }

  @override
  String get notifChannel => 'Zahlungserinnerungen';

  @override
  String get notifChannelHint => 'Erinnerungen an anstehende Abo-Zahlungen';

  @override
  String get settingsData => 'Daten';

  @override
  String get backupAction => 'Sichern';

  @override
  String get backupHint =>
      'Abos, Preisverlauf und Bilder in einer Datei speichern. Die Datei ist nicht verschlüsselt.';

  @override
  String get backupSaved => 'Sicherung gespeichert';

  @override
  String get backupFailed =>
      'Datei konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get restoreAction => 'Wiederherstellen';

  @override
  String get restoreHint => 'Eine zuvor gespeicherte Sicherungsdatei wählen';

  @override
  String get restoreTitle => 'Sicherung wiederherstellen?';

  @override
  String restoreFound(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Sicherung vom $date enthält $count Abos.',
      one: 'Die Sicherung vom $date enthält $count Abo.',
    );
    return '$_temp0';
  }

  @override
  String restoreReplaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Deine $count aktuellen Abos werden endgültig gelöscht und ersetzt.',
      one: 'Dein aktuelles Abo ($count) wird endgültig gelöscht und ersetzt.',
    );
    return '$_temp0';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abos wiederhergestellt',
      one: '$count Abo wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String get restoreInvalid =>
      'Diese Datei ist keine gültige WhenApp-Sicherung.';

  @override
  String get restoreNewer =>
      'Diese Sicherung stammt aus einer neueren Version. Aktualisiere zuerst die App.';

  @override
  String get restoreFailed =>
      'Wiederherstellung fehlgeschlagen. Deine aktuellen Abos sind unverändert.';

  @override
  String get csvAction => 'Für Excel exportieren';

  @override
  String get csvHint => 'Abo-Liste als CSV speichern';

  @override
  String get csvSaved => 'Liste gespeichert';

  @override
  String get csvPeriod => 'Zeitraum';

  @override
  String get csvTrialEnd => 'Ende des Probeabos';

  @override
  String get csvStatus => 'Status';

  @override
  String get csvActive => 'Aktiv';

  @override
  String get totalCurrency => 'Währung für Summen';

  @override
  String get totalCurrencySeparate => 'Getrennt anzeigen';

  @override
  String get totalCurrencyHint =>
      'Wählst du eine Währung, werden aktuelle Kurse aus dem Internet geladen. Deine Abos werden nicht gesendet.';

  @override
  String rateNote(String date) {
    return 'Umgerechnet zum Kurs vom $date';
  }

  @override
  String get rateFailed =>
      'Kurse nicht verfügbar, Beträge werden getrennt angezeigt';
}
