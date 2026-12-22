import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @navHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfa'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get navCalendar;

  /// No description provided for @navStats.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get navSettings;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @clear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get clear;

  /// No description provided for @yes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get no;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @all.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get all;

  /// No description provided for @genericError.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu: {error}'**
  String genericError(String error);

  /// No description provided for @importTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreden bul'**
  String get importTitle;

  /// No description provided for @searchSubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik ara'**
  String get searchSubscriptions;

  /// No description provided for @noSubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Henüz abonelik yok'**
  String get noSubscriptions;

  /// No description provided for @noSubscriptionsHint.
  ///
  /// In tr, this message translates to:
  /// **'Sağ alttaki butonla ilk aboneliğini ekle.'**
  String get noSubscriptionsHint;

  /// No description provided for @quickAddTemplate.
  ///
  /// In tr, this message translates to:
  /// **'Şablondan hızlı ekle'**
  String get quickAddTemplate;

  /// No description provided for @bulkAddStatement.
  ///
  /// In tr, this message translates to:
  /// **'Ekstre PDF\'inden toplu ekle'**
  String get bulkAddStatement;

  /// No description provided for @noResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı'**
  String get noResults;

  /// No description provided for @addSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik ekle'**
  String get addSubscription;

  /// No description provided for @pausedCount.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatılanlar ({count})'**
  String pausedCount(int count);

  /// No description provided for @groupThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get groupThisWeek;

  /// No description provided for @groupThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay'**
  String get groupThisMonth;

  /// No description provided for @groupLater.
  ///
  /// In tr, this message translates to:
  /// **'Daha sonra'**
  String get groupLater;

  /// No description provided for @monthlyTotal.
  ///
  /// In tr, this message translates to:
  /// **'Aylık toplam'**
  String get monthlyTotal;

  /// No description provided for @activeCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} aktif abonelik'**
  String activeCount(int count);

  /// No description provided for @inTrialCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} denemede'**
  String inTrialCount(int count);

  /// No description provided for @variableCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} değişken'**
  String variableCount(int count);

  /// No description provided for @nextPayment.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki: {when}'**
  String nextPayment(String when);

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get tomorrow;

  /// No description provided for @daysLeft.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün kaldı'**
  String daysLeft(int count);

  /// No description provided for @trialEndsToday.
  ///
  /// In tr, this message translates to:
  /// **'Deneme bugün bitiyor'**
  String get trialEndsToday;

  /// No description provided for @trialEndsTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Deneme yarın bitiyor'**
  String get trialEndsTomorrow;

  /// No description provided for @trialEndsIn.
  ///
  /// In tr, this message translates to:
  /// **'Deneme {count} gün sonra bitiyor'**
  String trialEndsIn(int count);

  /// No description provided for @variableAmount.
  ///
  /// In tr, this message translates to:
  /// **'Tutar değişken'**
  String get variableAmount;

  /// No description provided for @paused.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı'**
  String get paused;

  /// No description provided for @priceIncreased.
  ///
  /// In tr, this message translates to:
  /// **'Zamlandı'**
  String get priceIncreased;

  /// No description provided for @priceDecreased.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat düştü'**
  String get priceDecreased;

  /// No description provided for @deleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik silinsin mi?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" aboneliği kalıcı olarak silinecek.'**
  String deleteBody(String name);

  /// No description provided for @periodWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get periodWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get periodMonthly;

  /// No description provided for @periodYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get periodYearly;

  /// No description provided for @catEntertainment.
  ///
  /// In tr, this message translates to:
  /// **'Eğlence'**
  String get catEntertainment;

  /// No description provided for @catMusic.
  ///
  /// In tr, this message translates to:
  /// **'Müzik'**
  String get catMusic;

  /// No description provided for @catSoftware.
  ///
  /// In tr, this message translates to:
  /// **'Yazılım'**
  String get catSoftware;

  /// No description provided for @catBills.
  ///
  /// In tr, this message translates to:
  /// **'Fatura'**
  String get catBills;

  /// No description provided for @catEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get catEducation;

  /// No description provided for @catOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get catOther;

  /// No description provided for @editSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği düzenle'**
  String get editSubscription;

  /// No description provided for @newSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Yeni abonelik'**
  String get newSubscription;

  /// No description provided for @changeImage.
  ///
  /// In tr, this message translates to:
  /// **'Görseli değiştir'**
  String get changeImage;

  /// No description provided for @scanning.
  ///
  /// In tr, this message translates to:
  /// **'Taranıyor'**
  String get scanning;

  /// No description provided for @scanBill.
  ///
  /// In tr, this message translates to:
  /// **'Faturayı tara'**
  String get scanBill;

  /// No description provided for @pickTemplate.
  ///
  /// In tr, this message translates to:
  /// **'Şablondan seç'**
  String get pickTemplate;

  /// No description provided for @sectionSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik'**
  String get sectionSubscription;

  /// No description provided for @sectionPayment.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme'**
  String get sectionPayment;

  /// No description provided for @fieldName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get fieldName;

  /// No description provided for @fieldNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Netflix, Spotify, kira...'**
  String get fieldNameHint;

  /// No description provided for @fieldNameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad gir'**
  String get fieldNameRequired;

  /// No description provided for @fieldWebsite.
  ///
  /// In tr, this message translates to:
  /// **'Web sitesi'**
  String get fieldWebsite;

  /// No description provided for @fieldWebsiteHint.
  ///
  /// In tr, this message translates to:
  /// **'ornek.com'**
  String get fieldWebsiteHint;

  /// No description provided for @fieldWebsiteHelper.
  ///
  /// In tr, this message translates to:
  /// **'Logo bu siteden bulunur (isteğe bağlı)'**
  String get fieldWebsiteHelper;

  /// No description provided for @fieldVariable.
  ///
  /// In tr, this message translates to:
  /// **'Tutar her ay değişiyor'**
  String get fieldVariable;

  /// No description provided for @fieldAmount.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get fieldAmount;

  /// No description provided for @fieldAmountInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar gir'**
  String get fieldAmountInvalid;

  /// No description provided for @fieldCurrency.
  ///
  /// In tr, this message translates to:
  /// **'Para birimi'**
  String get fieldCurrency;

  /// No description provided for @fieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get fieldCategory;

  /// No description provided for @fieldStartDate.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç tarihi'**
  String get fieldStartDate;

  /// No description provided for @fieldTrialEnd.
  ///
  /// In tr, this message translates to:
  /// **'Deneme bitişi (isteğe bağlı)'**
  String get fieldTrialEnd;

  /// No description provided for @noTrial.
  ///
  /// In tr, this message translates to:
  /// **'Deneme yok'**
  String get noTrial;

  /// No description provided for @removeTrial.
  ///
  /// In tr, this message translates to:
  /// **'Denemeyi kaldır'**
  String get removeTrial;

  /// No description provided for @tracking.
  ///
  /// In tr, this message translates to:
  /// **'Takip ediliyor'**
  String get tracking;

  /// No description provided for @trackingOn.
  ///
  /// In tr, this message translates to:
  /// **'Toplama, takvime ve bildirimlere dahil'**
  String get trackingOn;

  /// No description provided for @trackingOff.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı: toplamdan, takvimden ve bildirimlerden çıkar'**
  String get trackingOff;

  /// No description provided for @priceHistory.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat geçmişi'**
  String get priceHistory;

  /// No description provided for @logoConsentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Logo bulunsun mu?'**
  String get logoConsentTitle;

  /// No description provided for @logoConsentBody.
  ///
  /// In tr, this message translates to:
  /// **'Listede olmayan servislerin logosunu internetten bulayım mı?'**
  String get logoConsentBody;

  /// No description provided for @pickFromGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get pickFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get removePhoto;

  /// No description provided for @removePhotoHint.
  ///
  /// In tr, this message translates to:
  /// **'Yerine logo ya da baş harf gösterilir'**
  String get removePhotoHint;

  /// No description provided for @camera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeri'**
  String get gallery;

  /// No description provided for @scanNothing.
  ///
  /// In tr, this message translates to:
  /// **'Faturada bilgi bulamadım'**
  String get scanNothing;

  /// No description provided for @scanCheck.
  ///
  /// In tr, this message translates to:
  /// **'Bilgileri kontrol et'**
  String get scanCheck;

  /// No description provided for @saveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi, tekrar dene.'**
  String get saveFailed;

  /// No description provided for @deleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Silinemedi, tekrar dene.'**
  String get deleteFailed;

  /// No description provided for @searchTemplates.
  ///
  /// In tr, this message translates to:
  /// **'Servis ara (Netflix, Spotify, Elektrik...)'**
  String get searchTemplates;

  /// No description provided for @noTemplates.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen şablon bulunamadı'**
  String get noTemplates;

  /// No description provided for @country.
  ///
  /// In tr, this message translates to:
  /// **'Ülke'**
  String get country;

  /// No description provided for @allCountries.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ülkeler'**
  String get allCountries;

  /// No description provided for @countryTr.
  ///
  /// In tr, this message translates to:
  /// **'Türkiye'**
  String get countryTr;

  /// No description provided for @countryUs.
  ///
  /// In tr, this message translates to:
  /// **'ABD'**
  String get countryUs;

  /// No description provided for @countryUk.
  ///
  /// In tr, this message translates to:
  /// **'Birleşik Krallık'**
  String get countryUk;

  /// No description provided for @countryDe.
  ///
  /// In tr, this message translates to:
  /// **'Almanya'**
  String get countryDe;

  /// No description provided for @countryEs.
  ///
  /// In tr, this message translates to:
  /// **'İspanya'**
  String get countryEs;

  /// No description provided for @countryFr.
  ///
  /// In tr, this message translates to:
  /// **'Fransa'**
  String get countryFr;

  /// No description provided for @billElectricity.
  ///
  /// In tr, this message translates to:
  /// **'Elektrik Faturası'**
  String get billElectricity;

  /// No description provided for @billGas.
  ///
  /// In tr, this message translates to:
  /// **'Doğalgaz Faturası'**
  String get billGas;

  /// No description provided for @billWater.
  ///
  /// In tr, this message translates to:
  /// **'Su Faturası'**
  String get billWater;

  /// No description provided for @previousMonth.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get nextMonth;

  /// No description provided for @noPayments.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme yok'**
  String get noPayments;

  /// No description provided for @noPaymentsOnDay.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün ödeme yok'**
  String get noPaymentsOnDay;

  /// No description provided for @statsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Özet için önce bir abonelik ekle'**
  String get statsEmpty;

  /// No description provided for @monthlySpending.
  ///
  /// In tr, this message translates to:
  /// **'Aylık harcama'**
  String get monthlySpending;

  /// No description provided for @yearlyAmount.
  ///
  /// In tr, this message translates to:
  /// **'Yılda {amount}'**
  String yearlyAmount(String amount);

  /// No description provided for @statsAllInTrial.
  ///
  /// In tr, this message translates to:
  /// **'Bu para birimindeki abonelikler deneme sürecinde. Deneme bitince ödemeler burada görünür.'**
  String get statsAllInTrial;

  /// No description provided for @statsByCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriye göre aylık dağılım'**
  String get statsByCategory;

  /// No description provided for @statsFootnote.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık ve yıllık abonelikler aylık karşılığına çevrilerek hesaplanır. Yıl 52 hafta kabul edilir.'**
  String get statsFootnote;

  /// No description provided for @statsPriceChanges.
  ///
  /// In tr, this message translates to:
  /// **'Son 12 ayda fiyat değişimleri'**
  String get statsPriceChanges;

  /// No description provided for @settingsNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get settingsNotifications;

  /// No description provided for @settingsReminder.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma zamanı'**
  String get settingsReminder;

  /// No description provided for @settingsReminderHint.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme gününden ne kadar önce, sabah 09:00\'da bildirim gelsin.'**
  String get settingsReminderHint;

  /// No description provided for @sameDay.
  ///
  /// In tr, this message translates to:
  /// **'Aynı gün'**
  String get sameDay;

  /// No description provided for @daysShort.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String daysShort(int count);

  /// No description provided for @settingsMonthlySummary.
  ///
  /// In tr, this message translates to:
  /// **'Aylık özet bildirimi'**
  String get settingsMonthlySummary;

  /// No description provided for @settingsMonthlySummaryHint.
  ///
  /// In tr, this message translates to:
  /// **'Her ayın 1\'inde sabah 09:00\'da o ayki ödeme özetini gönder'**
  String get settingsMonthlySummaryHint;

  /// No description provided for @settingsAppearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @systemLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Sistem dili'**
  String get systemLanguage;

  /// No description provided for @settingsLogos.
  ///
  /// In tr, this message translates to:
  /// **'Logolar'**
  String get settingsLogos;

  /// No description provided for @settingsLogoLookup.
  ///
  /// In tr, this message translates to:
  /// **'İnternetten logo bul'**
  String get settingsLogoLookup;

  /// No description provided for @settingsLogoLookupHint.
  ///
  /// In tr, this message translates to:
  /// **'Listede olmayan servislerin logosu internetten indirilir'**
  String get settingsLogoLookupHint;

  /// No description provided for @settingsSecurity.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik'**
  String get settingsSecurity;

  /// No description provided for @settingsBiometric.
  ///
  /// In tr, this message translates to:
  /// **'Biyometrik kilit'**
  String get settingsBiometric;

  /// No description provided for @settingsBiometricHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı parmak izi, yüz tanıma veya ekran kilidiyle koru'**
  String get settingsBiometricHint;

  /// No description provided for @settingsDeveloper.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirici'**
  String get settingsDeveloper;

  /// No description provided for @sendTestNotification.
  ///
  /// In tr, this message translates to:
  /// **'Test bildirimi gönder'**
  String get sendTestNotification;

  /// No description provided for @biometricUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda biyometrik kilit veya ekran kilidi bulunamadı.'**
  String get biometricUnavailable;

  /// No description provided for @biometricNotSetUp.
  ///
  /// In tr, this message translates to:
  /// **'Telefonunda parmak izi, yüz tanıma veya ekran kilidi tanımlı değil. Önce telefonun ayarlarından ekle.'**
  String get biometricNotSetUp;

  /// No description provided for @biometricLockedOut.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla hatalı deneme yapıldı. Biraz bekleyip tekrar dene.'**
  String get biometricLockedOut;

  /// No description provided for @biometricFailed.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanamadı, tekrar dene.'**
  String get biometricFailed;

  /// No description provided for @biometricEnableReason.
  ///
  /// In tr, this message translates to:
  /// **'Biyometrik kilidi açmak için doğrula'**
  String get biometricEnableReason;

  /// No description provided for @biometricDisableReason.
  ///
  /// In tr, this message translates to:
  /// **'Biyometrik kilidi kapatmak için doğrula'**
  String get biometricDisableReason;

  /// No description provided for @unlockReason.
  ///
  /// In tr, this message translates to:
  /// **'WhenApp kilidini açmak için doğrula'**
  String get unlockReason;

  /// No description provided for @lockedTitle.
  ///
  /// In tr, this message translates to:
  /// **'WhenApp kilitli'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için parmak izi, yüz tanıma veya ekran kilidini doğrula.'**
  String get lockedBody;

  /// No description provided for @unlock.
  ///
  /// In tr, this message translates to:
  /// **'Kilidi aç'**
  String get unlock;

  /// No description provided for @pickAnotherPdf.
  ///
  /// In tr, this message translates to:
  /// **'Başka PDF seç'**
  String get pickAnotherPdf;

  /// No description provided for @readingStatement.
  ///
  /// In tr, this message translates to:
  /// **'Ekstre inceleniyor...'**
  String get readingStatement;

  /// No description provided for @foundCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} abonelik bulundu'**
  String foundCount(int count);

  /// No description provided for @selectAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü seç'**
  String get selectAll;

  /// No description provided for @alreadyAdded.
  ///
  /// In tr, this message translates to:
  /// **'Zaten ekli'**
  String get alreadyAdded;

  /// No description provided for @addSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçilenleri ekle'**
  String get addSelected;

  /// No description provided for @importHeading.
  ///
  /// In tr, this message translates to:
  /// **'Kredi kartı ekstrenden abonelikleri bul'**
  String get importHeading;

  /// No description provided for @importBody.
  ///
  /// In tr, this message translates to:
  /// **'Banka ekstrenin PDF dosyasını seç. Netflix, Spotify, ChatGPT, iCloud, YouTube ve kurum faturaları tamamen cihazında ayrıştırılır; dosya saklanmaz ve internete gönderilmez.'**
  String get importBody;

  /// No description provided for @pickPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF ekstre seç'**
  String get pickPdf;

  /// No description provided for @importEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ekstrede bilinen bir abonelik bulunamadı'**
  String get importEmptyTitle;

  /// No description provided for @importEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'PDF yalnızca taranmış görsel içeriyorsa metin çıkarılamayabilir. Bankanın dijital PDF ekstresini deneyebilirsin.'**
  String get importEmptyBody;

  /// No description provided for @pdfUnreadable.
  ///
  /// In tr, this message translates to:
  /// **'PDF okunamadı. Başka bir dosya dene.'**
  String get pdfUnreadable;

  /// No description provided for @pdfLocked.
  ///
  /// In tr, this message translates to:
  /// **'PDF şifre korumalı'**
  String get pdfLocked;

  /// No description provided for @pdfWrongPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre hatalı. Tekrar dene.'**
  String get pdfWrongPassword;

  /// No description provided for @pdfEnterPassword.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreyi açmak için PDF şifresini gir (genellikle TCKN veya doğum yılı).'**
  String get pdfEnterPassword;

  /// No description provided for @pdfPassword.
  ///
  /// In tr, this message translates to:
  /// **'PDF şifresi'**
  String get pdfPassword;

  /// No description provided for @open.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get open;

  /// No description provided for @notifTitle.
  ///
  /// In tr, this message translates to:
  /// **'{label}: {name}'**
  String notifTitle(String label, String name);

  /// No description provided for @notifDueToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün ödeme günü'**
  String get notifDueToday;

  /// No description provided for @notifDueTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın ödeme günü'**
  String get notifDueTomorrow;

  /// No description provided for @notifDueIn.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün sonra ödeme günü'**
  String notifDueIn(int count);

  /// No description provided for @notifBillDay.
  ///
  /// In tr, this message translates to:
  /// **'Fatura günü'**
  String get notifBillDay;

  /// No description provided for @notifTrialBody.
  ///
  /// In tr, this message translates to:
  /// **'İptal etmezsen {amount} ödemeye başlayacaksın.'**
  String notifTrialBody(String amount);

  /// No description provided for @notifTrialBodyVariable.
  ///
  /// In tr, this message translates to:
  /// **'İptal etmezsen ödemeye başlayacaksın.'**
  String get notifTrialBodyVariable;

  /// No description provided for @notifMonthTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} özeti'**
  String notifMonthTitle(String month);

  /// No description provided for @notifMonthVariable.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay {count} değişken fatura günü var.'**
  String notifMonthVariable(int count);

  /// No description provided for @notifMonthFixed.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay {count} ödeme: {amounts}'**
  String notifMonthFixed(int count, String amounts);

  /// No description provided for @notifMonthExtra.
  ///
  /// In tr, this message translates to:
  /// **'+{count} değişken fatura'**
  String notifMonthExtra(int count);

  /// No description provided for @notifMonthDiff.
  ///
  /// In tr, this message translates to:
  /// **'Geçen aya göre {amount}'**
  String notifMonthDiff(String amount);

  /// No description provided for @notifChannel.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme hatırlatmaları'**
  String get notifChannel;

  /// No description provided for @notifChannelHint.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan abonelik ödemeleri için hatırlatmalar'**
  String get notifChannelHint;

  /// No description provided for @settingsData.
  ///
  /// In tr, this message translates to:
  /// **'Veriler'**
  String get settingsData;

  /// No description provided for @backupAction.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle'**
  String get backupAction;

  /// No description provided for @backupHint.
  ///
  /// In tr, this message translates to:
  /// **'Abonelikleri, fiyat geçmişini ve görselleri dosyaya kaydet. Dosya şifrelenmez.'**
  String get backupHint;

  /// No description provided for @backupSaved.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kaydedildi'**
  String get backupSaved;

  /// No description provided for @backupFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dosya kaydedilemedi, tekrar dene.'**
  String get backupFailed;

  /// No description provided for @restoreAction.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükle'**
  String get restoreAction;

  /// No description provided for @restoreHint.
  ///
  /// In tr, this message translates to:
  /// **'Daha önce aldığın yedek dosyasını seç'**
  String get restoreHint;

  /// No description provided for @restoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklensin mi?'**
  String get restoreTitle;

  /// No description provided for @restoreFound.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihli yedekte {count} abonelik var.'**
  String restoreFound(int count, String date);

  /// No description provided for @restoreReplaces.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda kayıtlı {count} abonelik kalıcı olarak silinecek ve yerine yedektekiler gelecek.'**
  String restoreReplaces(int count);

  /// No description provided for @restoreDone.
  ///
  /// In tr, this message translates to:
  /// **'{count} abonelik geri yüklendi'**
  String restoreDone(int count);

  /// No description provided for @restoreInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya geçerli bir WhenApp yedeği değil.'**
  String get restoreInvalid;

  /// No description provided for @restoreNewer.
  ///
  /// In tr, this message translates to:
  /// **'Bu yedek daha yeni bir sürümle alınmış. Önce uygulamayı güncelle.'**
  String get restoreNewer;

  /// No description provided for @restoreFailed.
  ///
  /// In tr, this message translates to:
  /// **'Geri yüklenemedi. Mevcut aboneliklerin değişmedi.'**
  String get restoreFailed;

  /// No description provided for @csvAction.
  ///
  /// In tr, this message translates to:
  /// **'Excel için dışa aktar'**
  String get csvAction;

  /// No description provided for @csvHint.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik listesini CSV olarak kaydet'**
  String get csvHint;

  /// No description provided for @csvSaved.
  ///
  /// In tr, this message translates to:
  /// **'Liste kaydedildi'**
  String get csvSaved;

  /// No description provided for @csvPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Dönem'**
  String get csvPeriod;

  /// No description provided for @csvTrialEnd.
  ///
  /// In tr, this message translates to:
  /// **'Deneme bitişi'**
  String get csvTrialEnd;

  /// No description provided for @csvStatus.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get csvStatus;

  /// No description provided for @csvActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get csvActive;

  /// No description provided for @totalCurrency.
  ///
  /// In tr, this message translates to:
  /// **'Toplam para birimi'**
  String get totalCurrency;

  /// No description provided for @totalCurrencySeparate.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı ayrı göster'**
  String get totalCurrencySeparate;

  /// No description provided for @totalCurrencyHint.
  ///
  /// In tr, this message translates to:
  /// **'Birim seçersen güncel kur internetten alınır. Aboneliklerin gönderilmez.'**
  String get totalCurrencyHint;

  /// No description provided for @rateNote.
  ///
  /// In tr, this message translates to:
  /// **'{date} kuruyla çevrildi'**
  String rateNote(String date);

  /// No description provided for @rateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kur alınamadı, tutarlar ayrı gösteriliyor'**
  String get rateFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
