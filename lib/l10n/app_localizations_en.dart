// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navStats => 'Summary';

  @override
  String get navSettings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get clear => 'Clear';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get all => 'All';

  @override
  String genericError(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get importTitle => 'Find in statement';

  @override
  String get searchSubscriptions => 'Search subscriptions';

  @override
  String get noSubscriptions => 'No subscriptions yet';

  @override
  String get noSubscriptionsHint =>
      'Add your first one with the button at the bottom right.';

  @override
  String get quickAddTemplate => 'Quick add from template';

  @override
  String get bulkAddStatement => 'Add several from a PDF statement';

  @override
  String get noResults => 'No results found';

  @override
  String get addSubscription => 'Add subscription';

  @override
  String pausedCount(int count) {
    return 'Paused ($count)';
  }

  @override
  String get groupThisWeek => 'This week';

  @override
  String get groupThisMonth => 'This month';

  @override
  String get groupLater => 'Later';

  @override
  String get monthlyTotal => 'Monthly total';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active subscriptions',
      one: '$count active subscription',
    );
    return '$_temp0';
  }

  @override
  String inTrialCount(int count) {
    return '$count in trial';
  }

  @override
  String variableCount(int count) {
    return '$count variable';
  }

  @override
  String nextPayment(String when) {
    return 'Next: $when';
  }

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
    );
    return '$_temp0';
  }

  @override
  String get trialEndsToday => 'Trial ends today';

  @override
  String get trialEndsTomorrow => 'Trial ends tomorrow';

  @override
  String trialEndsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trial ends in $count days',
      one: 'Trial ends in $count day',
    );
    return '$_temp0';
  }

  @override
  String get variableAmount => 'Amount varies';

  @override
  String get paused => 'Paused';

  @override
  String get priceIncreased => 'Price up';

  @override
  String get priceDecreased => 'Price down';

  @override
  String get deleteTitle => 'Delete subscription?';

  @override
  String deleteBody(String name) {
    return '\"$name\" will be permanently deleted.';
  }

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catMusic => 'Music';

  @override
  String get catSoftware => 'Software';

  @override
  String get catBills => 'Bills';

  @override
  String get catEducation => 'Education';

  @override
  String get catOther => 'Other';

  @override
  String get editSubscription => 'Edit subscription';

  @override
  String get newSubscription => 'New subscription';

  @override
  String get changeImage => 'Change image';

  @override
  String get scanning => 'Scanning';

  @override
  String get scanBill => 'Scan bill';

  @override
  String get pickTemplate => 'Pick a template';

  @override
  String get sectionSubscription => 'Subscription';

  @override
  String get sectionPayment => 'Payment';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldNameHint => 'Netflix, Spotify, rent...';

  @override
  String get fieldNameRequired => 'Enter a name';

  @override
  String get fieldWebsite => 'Website';

  @override
  String get fieldWebsiteHint => 'example.com';

  @override
  String get fieldWebsiteHelper =>
      'The logo is found from this site (optional)';

  @override
  String get fieldVariable => 'Amount changes every month';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldAmountInvalid => 'Enter a valid amount';

  @override
  String get fieldCurrency => 'Currency';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldStartDate => 'Start date';

  @override
  String get fieldTrialEnd => 'Trial end (optional)';

  @override
  String get noTrial => 'No trial';

  @override
  String get removeTrial => 'Remove trial';

  @override
  String get tracking => 'Tracked';

  @override
  String get trackingOn => 'Included in the total, calendar and notifications';

  @override
  String get trackingOff =>
      'Paused: left out of the total, calendar and notifications';

  @override
  String get priceHistory => 'Price history';

  @override
  String get logoConsentTitle => 'Find the logo?';

  @override
  String get logoConsentBody =>
      'Look up logos online for services that are not in the list?';

  @override
  String get pickFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get removePhotoHint => 'The logo or initial is shown instead';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get scanNothing => 'No details found on the bill';

  @override
  String get scanCheck => 'Please check the details';

  @override
  String get saveFailed => 'Could not save. Try again.';

  @override
  String get deleteFailed => 'Could not delete. Try again.';

  @override
  String get searchTemplates => 'Search services (Netflix, Spotify...)';

  @override
  String get noTemplates => 'No matching template';

  @override
  String get country => 'Country';

  @override
  String get allCountries => 'All countries';

  @override
  String get countryTr => 'Türkiye';

  @override
  String get countryUs => 'United States';

  @override
  String get countryUk => 'United Kingdom';

  @override
  String get countryDe => 'Germany';

  @override
  String get countryEs => 'Spain';

  @override
  String get countryFr => 'France';

  @override
  String get billElectricity => 'Electricity bill';

  @override
  String get billGas => 'Gas bill';

  @override
  String get billWater => 'Water bill';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get noPayments => 'No payments';

  @override
  String get noPaymentsOnDay => 'No payments on this day';

  @override
  String get statsEmpty => 'Add a subscription to see your summary';

  @override
  String get monthlySpending => 'Monthly spending';

  @override
  String yearlyAmount(String amount) {
    return '$amount per year';
  }

  @override
  String get statsAllInTrial =>
      'Subscriptions in this currency are in trial. Payments appear here once the trial ends.';

  @override
  String get statsByCategory => 'Monthly spending by category';

  @override
  String get statsFootnote =>
      'Weekly and yearly subscriptions are converted to a monthly amount. A year counts as 52 weeks.';

  @override
  String get statsPriceChanges => 'Price changes in the last 12 months';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsReminder => 'Reminder time';

  @override
  String get settingsReminderHint =>
      'How long before the payment day to notify you, at 9:00 AM.';

  @override
  String get sameDay => 'Same day';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonthlySummary => 'Monthly summary';

  @override
  String get settingsMonthlySummaryHint =>
      'Get that month’s payment summary on the 1st at 9:00 AM';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get systemLanguage => 'System language';

  @override
  String get settingsLogos => 'Logos';

  @override
  String get settingsLogoLookup => 'Find logos online';

  @override
  String get settingsLogoLookupHint =>
      'Logos for services not in the list are downloaded';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsBiometric => 'Biometric lock';

  @override
  String get settingsBiometricHint =>
      'Protect the app with fingerprint, face or screen lock';

  @override
  String get settingsDeveloper => 'Developer';

  @override
  String get sendTestNotification => 'Send test notification';

  @override
  String get biometricUnavailable =>
      'No biometric or screen lock is set up on this device.';

  @override
  String get biometricNotSetUp =>
      'No fingerprint, face or screen lock is set up on your phone. Add one in your phone’s settings first.';

  @override
  String get biometricLockedOut =>
      'Too many failed attempts. Wait a moment and try again.';

  @override
  String get biometricFailed => 'Could not verify. Try again.';

  @override
  String get biometricEnableReason => 'Verify to turn on biometric lock';

  @override
  String get biometricDisableReason => 'Verify to turn off biometric lock';

  @override
  String get unlockReason => 'Verify to unlock WhenApp';

  @override
  String get lockedTitle => 'WhenApp is locked';

  @override
  String get lockedBody =>
      'Use your fingerprint, face or screen lock to continue.';

  @override
  String get unlock => 'Unlock';

  @override
  String get pickAnotherPdf => 'Choose another PDF';

  @override
  String get readingStatement => 'Reading statement...';

  @override
  String foundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions found',
      one: '$count subscription found',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get alreadyAdded => 'Already added';

  @override
  String get addSelected => 'Add selected';

  @override
  String get importHeading => 'Find subscriptions in your card statement';

  @override
  String get importBody =>
      'Choose your bank statement as a PDF. It is read entirely on your device; the file is not stored or sent online. Works best with statements from Turkish banks.';

  @override
  String get pickPdf => 'Choose PDF statement';

  @override
  String get importEmptyTitle => 'No known subscription found in the statement';

  @override
  String get importEmptyBody =>
      'If the PDF is only a scanned image, its text may not be readable. Try the digital PDF from your bank.';

  @override
  String get pdfUnreadable => 'Could not read the PDF. Try another file.';

  @override
  String get pdfLocked => 'PDF is password protected';

  @override
  String get pdfWrongPassword => 'Wrong password. Try again.';

  @override
  String get pdfEnterPassword =>
      'Enter the PDF password to open the statement.';

  @override
  String get pdfPassword => 'PDF password';

  @override
  String get open => 'Open';

  @override
  String notifTitle(String label, String name) {
    return '$label: $name';
  }

  @override
  String get notifDueToday => 'Payment due today';

  @override
  String get notifDueTomorrow => 'Payment due tomorrow';

  @override
  String notifDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Payment due in $count days',
      one: 'Payment due in $count day',
    );
    return '$_temp0';
  }

  @override
  String get notifBillDay => 'Bill day';

  @override
  String notifTrialBody(String amount) {
    return 'You will start paying $amount unless you cancel.';
  }

  @override
  String get notifTrialBodyVariable =>
      'You will start paying unless you cancel.';

  @override
  String notifMonthTitle(String month) {
    return '$month summary';
  }

  @override
  String notifMonthVariable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variable bills are due this month.',
      one: '$count variable bill is due this month.',
    );
    return '$_temp0';
  }

  @override
  String notifMonthFixed(int count, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments this month: $amounts',
      one: '$count payment this month: $amounts',
    );
    return '$_temp0';
  }

  @override
  String notifMonthExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count variable bills',
      one: '+$count variable bill',
    );
    return '$_temp0';
  }

  @override
  String notifMonthDiff(String amount) {
    return '$amount vs last month';
  }

  @override
  String get notifChannel => 'Payment reminders';

  @override
  String get notifChannelHint => 'Reminders for upcoming subscription payments';

  @override
  String get settingsData => 'Data';

  @override
  String get backupAction => 'Back up';

  @override
  String get backupHint =>
      'Save subscriptions, price history and images to a file. The file is not encrypted.';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupFailed => 'Could not save the file. Try again.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoreHint => 'Choose a backup file you saved earlier';

  @override
  String get restoreTitle => 'Restore this backup?';

  @override
  String restoreFound(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The backup from $date has $count subscriptions.',
      one: 'The backup from $date has $count subscription.',
    );
    return '$_temp0';
  }

  @override
  String restoreReplaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The $count subscriptions you have now will be permanently deleted and replaced.',
      one:
          'The $count subscription you have now will be permanently deleted and replaced.',
    );
    return '$_temp0';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions restored',
      one: '$count subscription restored',
    );
    return '$_temp0';
  }

  @override
  String get restoreInvalid => 'This file is not a valid WhenApp backup.';

  @override
  String get restoreNewer =>
      'This backup was made with a newer version. Update the app first.';

  @override
  String get restoreFailed =>
      'Could not restore. Your current subscriptions are unchanged.';

  @override
  String get csvAction => 'Export for Excel';

  @override
  String get csvHint => 'Save the subscription list as CSV';

  @override
  String get csvSaved => 'List saved';

  @override
  String get csvPeriod => 'Period';

  @override
  String get csvTrialEnd => 'Trial end';

  @override
  String get csvStatus => 'Status';

  @override
  String get csvActive => 'Active';

  @override
  String get totalCurrency => 'Currency for totals';

  @override
  String get totalCurrencySeparate => 'Show separately';

  @override
  String get totalCurrencyHint =>
      'If you choose a currency, current rates are fetched online. Your subscriptions are not sent.';

  @override
  String rateNote(String date) {
    return 'Converted at $date rates';
  }

  @override
  String get rateFailed => 'Could not get rates; amounts are shown separately';
}
