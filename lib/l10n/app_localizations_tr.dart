// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navCalendar => 'Takvim';

  @override
  String get navStats => 'Özet';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get delete => 'Sil';

  @override
  String get close => 'Kapat';

  @override
  String get clear => 'Temizle';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get save => 'Kaydet';

  @override
  String get add => 'Ekle';

  @override
  String get all => 'Tümü';

  @override
  String genericError(String error) {
    return 'Bir hata oluştu: $error';
  }

  @override
  String get importTitle => 'Ekstreden bul';

  @override
  String get searchSubscriptions => 'Abonelik ara';

  @override
  String get noSubscriptions => 'Henüz abonelik yok';

  @override
  String get noSubscriptionsHint => 'Sağ alttaki butonla ilk aboneliğini ekle.';

  @override
  String get quickAddTemplate => 'Şablondan hızlı ekle';

  @override
  String get bulkAddStatement => 'Ekstre PDF\'inden toplu ekle';

  @override
  String get noResults => 'Sonuç bulunamadı';

  @override
  String get addSubscription => 'Abonelik ekle';

  @override
  String pausedCount(int count) {
    return 'Duraklatılanlar ($count)';
  }

  @override
  String get groupThisWeek => 'Bu hafta';

  @override
  String get groupThisMonth => 'Bu ay';

  @override
  String get groupLater => 'Daha sonra';

  @override
  String get monthlyTotal => 'Aylık toplam';

  @override
  String activeCount(int count) {
    return '$count aktif abonelik';
  }

  @override
  String inTrialCount(int count) {
    return '$count denemede';
  }

  @override
  String variableCount(int count) {
    return '$count değişken';
  }

  @override
  String nextPayment(String when) {
    return 'Sıradaki: $when';
  }

  @override
  String get today => 'Bugün';

  @override
  String get tomorrow => 'Yarın';

  @override
  String daysLeft(int count) {
    return '$count gün kaldı';
  }

  @override
  String get trialEndsToday => 'Deneme bugün bitiyor';

  @override
  String get trialEndsTomorrow => 'Deneme yarın bitiyor';

  @override
  String trialEndsIn(int count) {
    return 'Deneme $count gün sonra bitiyor';
  }

  @override
  String get variableAmount => 'Tutar değişken';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get priceIncreased => 'Zamlandı';

  @override
  String get priceDecreased => 'Fiyat düştü';

  @override
  String get deleteTitle => 'Abonelik silinsin mi?';

  @override
  String deleteBody(String name) {
    return '\"$name\" aboneliği kalıcı olarak silinecek.';
  }

  @override
  String get periodWeekly => 'Haftalık';

  @override
  String get periodMonthly => 'Aylık';

  @override
  String get periodYearly => 'Yıllık';

  @override
  String get catEntertainment => 'Eğlence';

  @override
  String get catMusic => 'Müzik';

  @override
  String get catSoftware => 'Yazılım';

  @override
  String get catBills => 'Fatura';

  @override
  String get catEducation => 'Eğitim';

  @override
  String get catOther => 'Diğer';

  @override
  String get editSubscription => 'Aboneliği düzenle';

  @override
  String get newSubscription => 'Yeni abonelik';

  @override
  String get changeImage => 'Görseli değiştir';

  @override
  String get scanning => 'Taranıyor';

  @override
  String get scanBill => 'Faturayı tara';

  @override
  String get pickTemplate => 'Şablondan seç';

  @override
  String get sectionSubscription => 'Abonelik';

  @override
  String get sectionPayment => 'Ödeme';

  @override
  String get fieldName => 'Ad';

  @override
  String get fieldNameHint => 'Netflix, Spotify, kira...';

  @override
  String get fieldNameRequired => 'Bir ad gir';

  @override
  String get fieldWebsite => 'Web sitesi';

  @override
  String get fieldWebsiteHint => 'ornek.com';

  @override
  String get fieldWebsiteHelper => 'Logo bu siteden bulunur (isteğe bağlı)';

  @override
  String get fieldVariable => 'Tutar her ay değişiyor';

  @override
  String get fieldAmount => 'Tutar';

  @override
  String get fieldAmountInvalid => 'Geçerli bir tutar gir';

  @override
  String get fieldCurrency => 'Para birimi';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldStartDate => 'Başlangıç tarihi';

  @override
  String get fieldTrialEnd => 'Deneme bitişi (isteğe bağlı)';

  @override
  String get noTrial => 'Deneme yok';

  @override
  String get removeTrial => 'Denemeyi kaldır';

  @override
  String get tracking => 'Takip ediliyor';

  @override
  String get trackingOn => 'Toplama, takvime ve bildirimlere dahil';

  @override
  String get trackingOff =>
      'Duraklatıldı: toplamdan, takvimden ve bildirimlerden çıkar';

  @override
  String get priceHistory => 'Fiyat geçmişi';

  @override
  String get logoConsentTitle => 'Logo bulunsun mu?';

  @override
  String get logoConsentBody =>
      'Listede olmayan servislerin logosunu internetten bulayım mı?';

  @override
  String get pickFromGallery => 'Galeriden seç';

  @override
  String get removePhoto => 'Fotoğrafı kaldır';

  @override
  String get removePhotoHint => 'Yerine logo ya da baş harf gösterilir';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get scanNothing => 'Faturada bilgi bulamadım';

  @override
  String get scanCheck => 'Bilgileri kontrol et';

  @override
  String get saveFailed => 'Kaydedilemedi, tekrar dene.';

  @override
  String get deleteFailed => 'Silinemedi, tekrar dene.';

  @override
  String get searchTemplates => 'Servis ara (Netflix, Spotify, Elektrik...)';

  @override
  String get noTemplates => 'Eşleşen şablon bulunamadı';

  @override
  String get country => 'Ülke';

  @override
  String get allCountries => 'Tüm ülkeler';

  @override
  String get countryTr => 'Türkiye';

  @override
  String get countryUs => 'ABD';

  @override
  String get countryUk => 'Birleşik Krallık';

  @override
  String get countryDe => 'Almanya';

  @override
  String get countryEs => 'İspanya';

  @override
  String get countryFr => 'Fransa';

  @override
  String get billElectricity => 'Elektrik Faturası';

  @override
  String get billGas => 'Doğalgaz Faturası';

  @override
  String get billWater => 'Su Faturası';

  @override
  String get previousMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String get noPayments => 'Ödeme yok';

  @override
  String get noPaymentsOnDay => 'Bu gün ödeme yok';

  @override
  String get statsEmpty => 'Özet için önce bir abonelik ekle';

  @override
  String get monthlySpending => 'Aylık harcama';

  @override
  String yearlyAmount(String amount) {
    return 'Yılda $amount';
  }

  @override
  String get statsAllInTrial =>
      'Bu para birimindeki abonelikler deneme sürecinde. Deneme bitince ödemeler burada görünür.';

  @override
  String get statsByCategory => 'Kategoriye göre aylık dağılım';

  @override
  String get statsFootnote =>
      'Haftalık ve yıllık abonelikler aylık karşılığına çevrilerek hesaplanır. Yıl 52 hafta kabul edilir.';

  @override
  String get statsPriceChanges => 'Son 12 ayda fiyat değişimleri';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsReminder => 'Hatırlatma zamanı';

  @override
  String get settingsReminderHint =>
      'Ödeme gününden ne kadar önce, sabah 09:00\'da bildirim gelsin.';

  @override
  String get sameDay => 'Aynı gün';

  @override
  String daysShort(int count) {
    return '$count gün';
  }

  @override
  String get settingsMonthlySummary => 'Aylık özet bildirimi';

  @override
  String get settingsMonthlySummaryHint =>
      'Her ayın 1\'inde sabah 09:00\'da o ayki ödeme özetini gönder';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get systemLanguage => 'Sistem dili';

  @override
  String get settingsLogos => 'Logolar';

  @override
  String get settingsLogoLookup => 'İnternetten logo bul';

  @override
  String get settingsLogoLookupHint =>
      'Listede olmayan servislerin logosu internetten indirilir';

  @override
  String get settingsSecurity => 'Güvenlik';

  @override
  String get settingsBiometric => 'Biyometrik kilit';

  @override
  String get settingsBiometricHint =>
      'Uygulamayı parmak izi, yüz tanıma veya ekran kilidiyle koru';

  @override
  String get settingsDeveloper => 'Geliştirici';

  @override
  String get sendTestNotification => 'Test bildirimi gönder';

  @override
  String get biometricUnavailable =>
      'Bu cihazda biyometrik kilit veya ekran kilidi bulunamadı.';

  @override
  String get biometricNotSetUp =>
      'Telefonunda parmak izi, yüz tanıma veya ekran kilidi tanımlı değil. Önce telefonun ayarlarından ekle.';

  @override
  String get biometricLockedOut =>
      'Çok fazla hatalı deneme yapıldı. Biraz bekleyip tekrar dene.';

  @override
  String get biometricFailed => 'Doğrulanamadı, tekrar dene.';

  @override
  String get biometricEnableReason => 'Biyometrik kilidi açmak için doğrula';

  @override
  String get biometricDisableReason =>
      'Biyometrik kilidi kapatmak için doğrula';

  @override
  String get unlockReason => 'WhenApp kilidini açmak için doğrula';

  @override
  String get lockedTitle => 'WhenApp kilitli';

  @override
  String get lockedBody =>
      'Devam etmek için parmak izi, yüz tanıma veya ekran kilidini doğrula.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get pickAnotherPdf => 'Başka PDF seç';

  @override
  String get readingStatement => 'Ekstre inceleniyor...';

  @override
  String foundCount(int count) {
    return '$count abonelik bulundu';
  }

  @override
  String get selectAll => 'Tümünü seç';

  @override
  String get alreadyAdded => 'Zaten ekli';

  @override
  String get addSelected => 'Seçilenleri ekle';

  @override
  String get importHeading => 'Kredi kartı ekstrenden abonelikleri bul';

  @override
  String get importBody =>
      'Banka ekstrenin PDF dosyasını seç. Netflix, Spotify, ChatGPT, iCloud, YouTube ve kurum faturaları tamamen cihazında ayrıştırılır; dosya saklanmaz ve internete gönderilmez.';

  @override
  String get pickPdf => 'PDF ekstre seç';

  @override
  String get importEmptyTitle => 'Ekstrede bilinen bir abonelik bulunamadı';

  @override
  String get importEmptyBody =>
      'PDF yalnızca taranmış görsel içeriyorsa metin çıkarılamayabilir. Bankanın dijital PDF ekstresini deneyebilirsin.';

  @override
  String get pdfUnreadable => 'PDF okunamadı. Başka bir dosya dene.';

  @override
  String get pdfLocked => 'PDF şifre korumalı';

  @override
  String get pdfWrongPassword => 'Şifre hatalı. Tekrar dene.';

  @override
  String get pdfEnterPassword =>
      'Ekstreyi açmak için PDF şifresini gir (genellikle TCKN veya doğum yılı).';

  @override
  String get pdfPassword => 'PDF şifresi';

  @override
  String get open => 'Aç';

  @override
  String notifTitle(String label, String name) {
    return '$label: $name';
  }

  @override
  String get notifDueToday => 'Bugün ödeme günü';

  @override
  String get notifDueTomorrow => 'Yarın ödeme günü';

  @override
  String notifDueIn(int count) {
    return '$count gün sonra ödeme günü';
  }

  @override
  String get notifBillDay => 'Fatura günü';

  @override
  String notifTrialBody(String amount) {
    return 'İptal etmezsen $amount ödemeye başlayacaksın.';
  }

  @override
  String get notifTrialBodyVariable => 'İptal etmezsen ödemeye başlayacaksın.';

  @override
  String notifMonthTitle(String month) {
    return '$month özeti';
  }

  @override
  String notifMonthVariable(int count) {
    return 'Bu ay $count değişken fatura günü var.';
  }

  @override
  String notifMonthFixed(int count, String amounts) {
    return 'Bu ay $count ödeme: $amounts';
  }

  @override
  String notifMonthExtra(int count) {
    return '+$count değişken fatura';
  }

  @override
  String notifMonthDiff(String amount) {
    return 'Geçen aya göre $amount';
  }

  @override
  String get notifChannel => 'Ödeme hatırlatmaları';

  @override
  String get notifChannelHint =>
      'Yaklaşan abonelik ödemeleri için hatırlatmalar';

  @override
  String get settingsData => 'Veriler';

  @override
  String get backupAction => 'Yedekle';

  @override
  String get backupHint =>
      'Abonelikleri, fiyat geçmişini ve görselleri dosyaya kaydet. Dosya şifrelenmez.';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get backupFailed => 'Dosya kaydedilemedi, tekrar dene.';

  @override
  String get restoreAction => 'Geri yükle';

  @override
  String get restoreHint => 'Daha önce aldığın yedek dosyasını seç';

  @override
  String get restoreTitle => 'Yedek geri yüklensin mi?';

  @override
  String restoreFound(int count, String date) {
    return '$date tarihli yedekte $count abonelik var.';
  }

  @override
  String restoreReplaces(int count) {
    return 'Şu anda kayıtlı $count abonelik kalıcı olarak silinecek ve yerine yedektekiler gelecek.';
  }

  @override
  String restoreDone(int count) {
    return '$count abonelik geri yüklendi';
  }

  @override
  String get restoreInvalid => 'Bu dosya geçerli bir WhenApp yedeği değil.';

  @override
  String get restoreNewer =>
      'Bu yedek daha yeni bir sürümle alınmış. Önce uygulamayı güncelle.';

  @override
  String get restoreFailed =>
      'Geri yüklenemedi. Mevcut aboneliklerin değişmedi.';

  @override
  String get csvAction => 'Excel için dışa aktar';

  @override
  String get csvHint => 'Abonelik listesini CSV olarak kaydet';

  @override
  String get csvSaved => 'Liste kaydedildi';

  @override
  String get csvPeriod => 'Dönem';

  @override
  String get csvTrialEnd => 'Deneme bitişi';

  @override
  String get csvStatus => 'Durum';

  @override
  String get csvActive => 'Aktif';

  @override
  String get totalCurrency => 'Toplam para birimi';

  @override
  String get totalCurrencySeparate => 'Ayrı ayrı göster';

  @override
  String get totalCurrencyHint =>
      'Birim seçersen güncel kur internetten alınır. Aboneliklerin gönderilmez.';

  @override
  String rateNote(String date) {
    return '$date kuruyla çevrildi';
  }

  @override
  String get rateFailed => 'Kur alınamadı, tutarlar ayrı gösteriliyor';
}
