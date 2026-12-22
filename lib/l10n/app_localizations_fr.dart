// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navStats => 'Bilan';

  @override
  String get navSettings => 'Réglages';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get close => 'Fermer';

  @override
  String get clear => 'Effacer';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get save => 'Enregistrer';

  @override
  String get add => 'Ajouter';

  @override
  String get all => 'Toutes';

  @override
  String genericError(String error) {
    return 'Une erreur est survenue : $error';
  }

  @override
  String get importTitle => 'Depuis un relevé';

  @override
  String get searchSubscriptions => 'Rechercher un abonnement';

  @override
  String get noSubscriptions => 'Aucun abonnement pour l’instant';

  @override
  String get noSubscriptionsHint =>
      'Ajoutez le premier avec le bouton en bas à droite.';

  @override
  String get quickAddTemplate => 'Ajout rapide depuis un modèle';

  @override
  String get bulkAddStatement => 'En ajouter plusieurs depuis un relevé PDF';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get addSubscription => 'Ajouter un abonnement';

  @override
  String pausedCount(int count) {
    return 'En pause ($count)';
  }

  @override
  String get groupThisWeek => 'Cette semaine';

  @override
  String get groupThisMonth => 'Ce mois-ci';

  @override
  String get groupLater => 'Plus tard';

  @override
  String get monthlyTotal => 'Total mensuel';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements actifs',
      one: '$count abonnement actif',
    );
    return '$_temp0';
  }

  @override
  String inTrialCount(int count) {
    return '$count à l’essai';
  }

  @override
  String variableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variables',
      one: '$count variable',
    );
    return '$_temp0';
  }

  @override
  String nextPayment(String when) {
    return 'Prochain : $when';
  }

  @override
  String get today => 'Aujourd’hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String get trialEndsToday => 'L’essai se termine aujourd’hui';

  @override
  String get trialEndsTomorrow => 'L’essai se termine demain';

  @override
  String trialEndsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L’essai se termine dans $count jours',
      one: 'L’essai se termine dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String get variableAmount => 'Montant variable';

  @override
  String get paused => 'En pause';

  @override
  String get priceIncreased => 'En hausse';

  @override
  String get priceDecreased => 'En baisse';

  @override
  String get deleteTitle => 'Supprimer l’abonnement ?';

  @override
  String deleteBody(String name) {
    return '« $name » sera définitivement supprimé.';
  }

  @override
  String get periodWeekly => 'Hebdo';

  @override
  String get periodMonthly => 'Mensuel';

  @override
  String get periodYearly => 'Annuel';

  @override
  String get catEntertainment => 'Divertissement';

  @override
  String get catMusic => 'Musique';

  @override
  String get catSoftware => 'Logiciels';

  @override
  String get catBills => 'Factures';

  @override
  String get catEducation => 'Éducation';

  @override
  String get catOther => 'Autres';

  @override
  String get editSubscription => 'Modifier l’abonnement';

  @override
  String get newSubscription => 'Nouvel abonnement';

  @override
  String get changeImage => 'Changer l’image';

  @override
  String get scanning => 'Analyse en cours';

  @override
  String get scanBill => 'Scanner une facture';

  @override
  String get pickTemplate => 'Choisir un modèle';

  @override
  String get sectionSubscription => 'Abonnement';

  @override
  String get sectionPayment => 'Paiement';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldNameHint => 'Netflix, Spotify, loyer...';

  @override
  String get fieldNameRequired => 'Saisissez un nom';

  @override
  String get fieldWebsite => 'Site web';

  @override
  String get fieldWebsiteHint => 'exemple.fr';

  @override
  String get fieldWebsiteHelper =>
      'Le logo est récupéré depuis ce site (facultatif)';

  @override
  String get fieldVariable => 'Le montant change chaque mois';

  @override
  String get fieldAmount => 'Montant';

  @override
  String get fieldAmountInvalid => 'Saisissez un montant valide';

  @override
  String get fieldCurrency => 'Devise';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldStartDate => 'Date de début';

  @override
  String get fieldTrialEnd => 'Fin de l’essai (facultatif)';

  @override
  String get noTrial => 'Pas d’essai';

  @override
  String get removeTrial => 'Retirer l’essai';

  @override
  String get tracking => 'Suivi';

  @override
  String get trackingOn =>
      'Inclus dans le total, le calendrier et les notifications';

  @override
  String get trackingOff =>
      'En pause : exclu du total, du calendrier et des notifications';

  @override
  String get priceHistory => 'Historique des prix';

  @override
  String get logoConsentTitle => 'Rechercher le logo ?';

  @override
  String get logoConsentBody =>
      'Rechercher en ligne les logos des services absents de la liste ?';

  @override
  String get pickFromGallery => 'Choisir dans la galerie';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get removePhotoHint => 'Le logo ou l’initiale s’affichera à la place';

  @override
  String get camera => 'Appareil photo';

  @override
  String get gallery => 'Galerie';

  @override
  String get scanNothing => 'Aucune information trouvée sur la facture';

  @override
  String get scanCheck => 'Vérifiez les informations';

  @override
  String get saveFailed => 'Échec de l’enregistrement. Réessayez.';

  @override
  String get deleteFailed => 'Échec de la suppression. Réessayez.';

  @override
  String get searchTemplates => 'Rechercher un service (Netflix, Spotify...)';

  @override
  String get noTemplates => 'Aucun modèle correspondant';

  @override
  String get country => 'Pays';

  @override
  String get allCountries => 'Tous les pays';

  @override
  String get countryTr => 'Turquie';

  @override
  String get countryUs => 'États-Unis';

  @override
  String get countryUk => 'Royaume-Uni';

  @override
  String get countryDe => 'Allemagne';

  @override
  String get countryEs => 'Espagne';

  @override
  String get countryFr => 'France';

  @override
  String get billElectricity => 'Facture d’électricité';

  @override
  String get billGas => 'Facture de gaz';

  @override
  String get billWater => 'Facture d’eau';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get noPayments => 'Aucun paiement';

  @override
  String get noPaymentsOnDay => 'Aucun paiement ce jour-là';

  @override
  String get statsEmpty => 'Ajoutez un abonnement pour voir votre bilan';

  @override
  String get monthlySpending => 'Dépenses mensuelles';

  @override
  String yearlyAmount(String amount) {
    return '$amount par an';
  }

  @override
  String get statsAllInTrial =>
      'Les abonnements dans cette devise sont à l’essai. Les paiements apparaîtront ici à la fin de l’essai.';

  @override
  String get statsByCategory => 'Répartition mensuelle par catégorie';

  @override
  String get statsFootnote =>
      'Les abonnements hebdomadaires et annuels sont convertis en montant mensuel. Une année compte 52 semaines.';

  @override
  String get statsPriceChanges => 'Évolution des prix sur 12 mois';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsReminder => 'Moment du rappel';

  @override
  String get settingsReminderHint =>
      'Combien de temps avant le paiement vous prévenir, à 9 h 00.';

  @override
  String get sameDay => 'Jour J';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonthlySummary => 'Bilan mensuel';

  @override
  String get settingsMonthlySummaryHint =>
      'Recevez le bilan des paiements du mois le 1er à 9 h 00';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get settingsLogos => 'Logos';

  @override
  String get settingsLogoLookup => 'Rechercher les logos en ligne';

  @override
  String get settingsLogoLookupHint =>
      'Les logos des services absents de la liste sont téléchargés';

  @override
  String get settingsSecurity => 'Sécurité';

  @override
  String get settingsBiometric => 'Verrouillage biométrique';

  @override
  String get settingsBiometricHint =>
      'Protégez l’app par empreinte, visage ou verrouillage de l’écran';

  @override
  String get settingsDeveloper => 'Développeur';

  @override
  String get sendTestNotification => 'Envoyer une notification de test';

  @override
  String get biometricUnavailable =>
      'Aucun verrouillage biométrique ou d’écran n’est configuré sur cet appareil.';

  @override
  String get biometricNotSetUp =>
      'Aucune empreinte, aucun visage ni verrouillage d’écran n’est configuré sur votre téléphone. Ajoutez-en d’abord dans ses réglages.';

  @override
  String get biometricLockedOut =>
      'Trop de tentatives échouées. Patientez un instant, puis réessayez.';

  @override
  String get biometricFailed => 'Échec de la vérification. Réessayez.';

  @override
  String get biometricEnableReason =>
      'Confirmez votre identité pour activer le verrouillage biométrique';

  @override
  String get biometricDisableReason =>
      'Confirmez votre identité pour désactiver le verrouillage biométrique';

  @override
  String get unlockReason =>
      'Confirmez votre identité pour déverrouiller WhenApp';

  @override
  String get lockedTitle => 'WhenApp est verrouillée';

  @override
  String get lockedBody =>
      'Utilisez votre empreinte, votre visage ou le verrouillage de l’écran pour continuer.';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get pickAnotherPdf => 'Choisir un autre PDF';

  @override
  String get readingStatement => 'Lecture du relevé...';

  @override
  String foundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements trouvés',
      one: '$count abonnement trouvé',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get alreadyAdded => 'Déjà ajouté';

  @override
  String get addSelected => 'Ajouter la sélection';

  @override
  String get importHeading =>
      'Trouvez vos abonnements dans votre relevé de carte';

  @override
  String get importBody =>
      'Choisissez votre relevé bancaire en PDF. Il est lu uniquement sur votre appareil, sans être conservé ni envoyé en ligne. Fonctionne mieux avec les relevés de banques turques.';

  @override
  String get pickPdf => 'Choisir un relevé PDF';

  @override
  String get importEmptyTitle => 'Aucun abonnement connu trouvé dans le relevé';

  @override
  String get importEmptyBody =>
      'Si le PDF n’est qu’une image numérisée, son texte peut être illisible. Essayez le PDF numérique de votre banque.';

  @override
  String get pdfUnreadable =>
      'Impossible de lire le PDF. Essayez un autre fichier.';

  @override
  String get pdfLocked => 'Le PDF est protégé par mot de passe';

  @override
  String get pdfWrongPassword => 'Mot de passe incorrect. Réessayez.';

  @override
  String get pdfEnterPassword =>
      'Saisissez le mot de passe du PDF pour ouvrir le relevé.';

  @override
  String get pdfPassword => 'Mot de passe du PDF';

  @override
  String get open => 'Ouvrir';

  @override
  String notifTitle(String label, String name) {
    return '$label : $name';
  }

  @override
  String get notifDueToday => 'Paiement aujourd’hui';

  @override
  String get notifDueTomorrow => 'Paiement demain';

  @override
  String notifDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paiement dans $count jours',
      one: 'Paiement dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String get notifBillDay => 'Jour de facture';

  @override
  String notifTrialBody(String amount) {
    return 'Sans résiliation, vous commencerez à payer $amount.';
  }

  @override
  String get notifTrialBodyVariable =>
      'Sans résiliation, vous commencerez à payer.';

  @override
  String notifMonthTitle(String month) {
    return 'Bilan : $month';
  }

  @override
  String notifMonthVariable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures variables ce mois-ci.',
      one: '$count facture variable ce mois-ci.',
    );
    return '$_temp0';
  }

  @override
  String notifMonthFixed(int count, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements ce mois-ci : $amounts',
      one: '$count paiement ce mois-ci : $amounts',
    );
    return '$_temp0';
  }

  @override
  String notifMonthExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count factures variables',
      one: '+$count facture variable',
    );
    return '$_temp0';
  }

  @override
  String notifMonthDiff(String amount) {
    return '$amount par rapport au mois dernier';
  }

  @override
  String get notifChannel => 'Rappels de paiement';

  @override
  String get notifChannelHint =>
      'Rappels des prochains paiements d’abonnements';

  @override
  String get settingsData => 'Données';

  @override
  String get backupAction => 'Sauvegarder';

  @override
  String get backupHint =>
      'Enregistrez abonnements, historique des prix et images dans un fichier. Le fichier n’est pas chiffré.';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String get backupFailed => 'Impossible d’enregistrer le fichier. Réessayez.';

  @override
  String get restoreAction => 'Restaurer';

  @override
  String get restoreHint => 'Choisissez un fichier de sauvegarde existant';

  @override
  String get restoreTitle => 'Restaurer cette sauvegarde ?';

  @override
  String restoreFound(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La sauvegarde du $date contient $count abonnements.',
      one: 'La sauvegarde du $date contient $count abonnement.',
    );
    return '$_temp0';
  }

  @override
  String restoreReplaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vos $count abonnements actuels seront définitivement supprimés et remplacés.',
      one:
          'Votre abonnement actuel ($count) sera définitivement supprimé et remplacé.',
    );
    return '$_temp0';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements restaurés',
      one: '$count abonnement restauré',
    );
    return '$_temp0';
  }

  @override
  String get restoreInvalid =>
      'Ce fichier n’est pas une sauvegarde WhenApp valide.';

  @override
  String get restoreNewer =>
      'Cette sauvegarde provient d’une version plus récente. Mettez d’abord l’app à jour.';

  @override
  String get restoreFailed =>
      'Échec de la restauration. Vos abonnements actuels sont inchangés.';

  @override
  String get csvAction => 'Exporter pour Excel';

  @override
  String get csvHint => 'Enregistrez la liste des abonnements en CSV';

  @override
  String get csvSaved => 'Liste enregistrée';

  @override
  String get csvPeriod => 'Période';

  @override
  String get csvTrialEnd => 'Fin de l’essai';

  @override
  String get csvStatus => 'Statut';

  @override
  String get csvActive => 'Actif';

  @override
  String get totalCurrency => 'Devise des totaux';

  @override
  String get totalCurrencySeparate => 'Afficher séparément';

  @override
  String get totalCurrencyHint =>
      'Si vous choisissez une devise, les taux sont récupérés en ligne. Vos abonnements ne sont pas envoyés.';

  @override
  String rateNote(String date) {
    return 'Converti au taux du $date';
  }

  @override
  String get rateFailed =>
      'Taux indisponibles, les montants sont affichés séparément';
}
