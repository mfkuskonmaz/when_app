# Fotoğraftan Fatura Okuma ve Değişken Tutarlı Fatura — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Aboneliklere "tutar her ay değişiyor" seçeneği eklemek ve yeni abonelik formunu faturanın fotoğrafından/ekran görüntüsünden doldurmak.

**Architecture:** `subscriptions` tablosuna `isVariableAmount` sütunu (şema v4). Toplam/istatistik/takvim/bildirim bu işarete bakar. OCR: ML Kit cihazda metni okur → saf Dart `parseBill` metinden `ScannedBill` çıkarır → form yalnızca bulunan alanları doldurur. Tanıyıcı ve resim seçici Riverpod provider arkasında; testlerde override edilir.

**Tech Stack:** Flutter 3.50, Riverpod 3, Drift 2.35, image_picker, google_mlkit_text_recognition (yeni).

**Spec:** `docs/superpowers/specs/2026-12-17-ocr-ve-degisken-fatura-design.md`

## Global Constraints

- Görev dışı dosyalara biçimlendirme dahil dokunulmaz; repo geneline `dart format` çalıştırılmaz. Yalnızca değiştirilen dosyalar.
- Commit mesajları: Türkçe yapı, İngilizce terimler (`feat:`, `fix:`, `test:`), **Co-Authored-By satırı yok**.
- Kullanıcıya görünen metinler (birebir): `Tutar her ay değişiyor`, `Tutar değişken`, `Fatura günü`, `📷 Faturayı tara`, `Kamera`, `Galeri`, `Bilgileri kontrol et`, `Faturada bilgi bulamadım`.
- Fatura internete gönderilmez, taranan fotoğraf saklanmaz, otomatik kayıt yapılmaz.
- Değişken kayıtlarda `amount` = 0 saklanır ve hiçbir yerde "0 ₺" görünmez.
- Her görev sonunda: `flutter analyze` temiz, `flutter test` tamamı geçer.
- Drift kodu üretimi: `dart run build_runner build --delete-conflicting-outputs`.

## Review Focus

1. **Yalnızca değişken aboneliği olan para birimi:** Ana sayfa özet kartında "0 $" satırı çıkmamalı; Özet ekranında o para birimi seçenek olmamalı. Tüm aktif abonelikler değişkense Özet ekranı çökmemeli (`currencies.first` boş listede). → Task 2 testleri.
2. **Gerçek dünya tutar biçimleri:** `1.234,56 TL`, `₺229,99`, `229,99TL`, `$9.99`, `€ 4,99`, `TRY 1.299,00`; tarih/telefon/abone no gibi sayılar tutar sanılmamalı. → Task 5 testleri.
3. **Geçersiz tarihler:** `31.02.2026` gibi var olmayan tarih atlanmalı, sonraki geçerli tarih alınmalı. → Task 5 testi.
4. **Değişken kaydı düzenleyip anahtarı kapatmak:** Tutar alanı boş (0 yazılmamalı) gelir ve doğrulama tutar ister. → Task 4 testi.
5. **Resim seçiminden vazgeçme / tanıyıcının hata atması:** Vazgeçince hiçbir şey olmaz; hata olursa uygulama çökmez, `Faturada bilgi bulamadım` gösterilir, buton tekrar kullanılabilir. → Task 7 testleri.

---

### Task 1: `isVariableAmount` alanı ve şema v4

**Files:**
- Modify: `lib/features/subscriptions/data/subscriptions_table.dart`
- Modify: `lib/core/database/app_database.dart` (+ üretilen `app_database.g.dart`)
- Modify: `lib/features/subscriptions/domain/subscription.dart`
- Modify: `lib/features/subscriptions/data/subscription_repository.dart` (`_toDomain`, `_toCompanion`)
- Test: `test/core/database/migration_test.dart`, `test/features/subscriptions/subscription_repository_test.dart`

**Interfaces:**
- Produces: `Subscription.isVariableAmount` (`bool`, varsayılan `false`), `copyWith({bool? isVariableAmount})`, `fromMap`/`toMap` anahtarı `'isVariableAmount'` (int 0/1, diğer bool alan `isActive` gibi).

- [ ] **Step 1: Failing testler**
  - `migration_test.dart`: `'v3 veritabanı v4e yükselir, eski satır değişken değildir'` — v3 şeması (mevcut v2 şeması + `icon_path TEXT NULL, icon_source TEXT NULL, website TEXT NULL`), `PRAGMA user_version = 3`, tek satır; okunan kayıtta `expect(s.isVariableAmount, isFalse)` ve diğer alanlar korunur.
  - `subscription_repository_test.dart`: `'değişken tutar işareti kaydedilir ve okunur'` — `isVariableAmount: true, amount: 0` ile `add`, `watchAll().first.single.isVariableAmount` → `isTrue`; `update` ile `false` yapınca `isFalse`.
- [ ] **Step 2:** `flutter test test/core/database/migration_test.dart test/features/subscriptions/subscription_repository_test.dart` → derleme hatasıyla FAIL.
- [ ] **Step 3:** Tabloya `BoolColumn get isVariableAmount => boolean().withDefault(const Constant(false))();`; `schemaVersion` 4; `onUpgrade` içine `if (from < 4) await m.addColumn(subscriptions, subscriptions.isVariableAmount);`. Model ve depo eşlemeleri. build_runner.
- [ ] **Step 4:** Aynı testler + `flutter test` → PASS.
- [ ] **Step 5:** Commit: `feat: veritabanı v4, aboneliğe isVariableAmount alanı eklendi`

### Task 2: Değişken kayıtlar toplamlara girmez

**Files:**
- Modify: `lib/features/stats/domain/spending_stats.dart` (`summarize`)
- Modify: `lib/features/subscriptions/domain/home_summary.dart` (`buildHomeSummary`)
- Modify: `lib/features/stats/presentation/stats_page.dart` (para birimi listesi + boş durum)
- Modify: `lib/features/calendar/presentation/calendar_page.dart` (`_monthTotals`)
- Test: `test/features/stats/spending_stats_test.dart`, `test/features/subscriptions/home_summary_test.dart`, `test/features/stats/stats_page_test.dart`, `test/features/calendar/calendar_page_test.dart`

**Interfaces:**
- Consumes: `Subscription.isVariableAmount` (Task 1).
- Produces: `SpendingSummary.variableCount` (`int`, varsayılan 0) — toplama girmeyen aktif değişken kayıt sayısı. `count` değişkenleri içermez.

- [ ] **Step 1: Failing testler**
  - `spending_stats_test`: `'değişken tutarlı kayıtlar toplama girmez ama ayrıca sayılır'` — 100 TRY aylık + değişken (amount 0) TRY; `monthlyTotal == 100`, `byCategory` değişkenin kategorisini içermez, `count == 1`, `variableCount == 1`.
  - `home_summary_test`: `'yalnızca değişken kaydı olan para birimi toplamlarda görünmez'` — 100 TRY + değişken USD → `monthlyTotals.keys == ['TRY']`; `activeCount == 2`; değişken kaydın ödeme günü daha yakınsa `nextInDays` onu gösterir.
  - `stats_page_test`: `'tüm abonelikler değişkense özet ekranı çökmez'` — yalnızca değişken kayıtla sayfa açılır, istisna yok, mevcut boş durum metni görünür; `'değişken-yalnız para birimi seçenek olarak görünmez'`.
  - `calendar_page_test`: `'değişken kayıt ay toplamına girmez'` — aynı ay içinde 100 TRY + değişken TRY → ay toplamı `formatMoney(100, 'TRY')`.
- [ ] **Step 2:** Bu testler → FAIL.
- [ ] **Step 3:** `summarize` ve `_monthTotals` değişkenleri atlar; `buildHomeSummary` para birimlerini değişken olmayan aktif kayıtlardan alır (ödeme günü hesabı tüm aktifleri kapsamaya devam eder); `stats_page` para birimlerini değişken olmayan aktiflerden toplar, liste boşsa mevcut "abonelik yok" boş durumunu gösterir. Özet altyazısına değişken sayısı eklemek uygulayıcının kararı (ör. `· 2 değişken`).
- [ ] **Step 4:** `flutter test` → PASS.
- [ ] **Step 5:** Commit: `feat: değişken tutarlı abonelikler toplam ve istatistiklere girmez`

### Task 3: Kart, takvim ve bildirimde "Tutar değişken"

**Files:**
- Modify: `lib/features/subscriptions/presentation/widgets/subscription_card.dart`
- Modify: `lib/features/calendar/presentation/calendar_page.dart` (gün listesindeki tutar metni)
- Modify: `lib/features/notifications/domain/reminder_schedule.dart`, `lib/features/notifications/domain/trial_reminder.dart`
- Modify: `lib/core/notifications/notification_service.dart`, `lib/features/notifications/data/notification_providers.dart` (`_reminderKey`)
- Test: `test/features/subscriptions/home_page_test.dart`, `test/features/calendar/calendar_page_test.dart`, `test/features/reminder_schedule_test.dart`, `test/features/notifications/trial_reminder_test.dart`, `test/features/notifications/reminder_sync_test.dart`

**Interfaces:**
- Produces:
  - `String paymentReminderBody(Subscription s, DateTime paymentDate)` (`reminder_schedule.dart`) — sabit: `'${formatMoney(s.amount, s.currency)} · ${formatDate(paymentDate)}'` (bugünkü metin); değişken: `'Fatura günü · ${formatDate(paymentDate)}'`.
  - `String trialReminderBody(Subscription s)` (`trial_reminder.dart`) — sabit: bugünkü `'İptal etmezsen ${formatMoney(...)} ödemeye başlayacaksın.'`; değişken: `'İptal etmezsen ödemeye başlayacaksın.'`.
  - `String amountLabel(Subscription s)` (`lib/core/utils/formatters.dart`) — değişkense `'Tutar değişken'`, değilse `formatMoney(s.amount, s.currency)`. Kart ve takvim bunu kullanır.

- [ ] **Step 1: Failing testler**
  - `reminder_schedule_test`: `'değişken kaydın bildirim gövdesi tutar içermez'` → `paymentReminderBody(variable, DateTime(2026,12,20))` `startsWith('Fatura günü · ')` ve `₺` içermez; sabit kayıt için mevcut biçim.
  - `trial_reminder_test`: değişken için `'İptal etmezsen ödemeye başlayacaksın.'`.
  - `home_page_test`: `'değişken kart Tutar değişken yazar, 0 göstermez'` — `find.text('Tutar değişken')` bir, `find.textContaining('0,00')` yok; `DaysChip` görünür.
  - `calendar_page_test`: değişken kaydın olduğu gün seçilince `Tutar değişken` görünür.
  - `reminder_sync_test`: `isVariableAmount` değişince yeniden planlama tetiklenir (mevcut testlerin desenine göre).
- [ ] **Step 2:** → FAIL.
- [ ] **Step 3:** Fonksiyonları ekle; `notification_service.dart` içindeki iki satır içi gövde bu fonksiyonları çağırır; `_reminderKey` demetine `s.isVariableAmount` eklenir; kart ve takvim `amountLabel` kullanır.
- [ ] **Step 4:** `flutter test` → PASS.
- [ ] **Step 5:** Commit: `feat: değişken tutarlı abonelikler kart, takvim ve bildirimde tutarsız gösterilir`

### Task 4: Formda "Tutar her ay değişiyor" anahtarı

**Files:**
- Modify: `lib/features/subscriptions/presentation/subscription_form_page.dart`
- Test: `test/features/subscriptions/form_flow_test.dart`

**Interfaces:**
- Consumes: `Subscription.isVariableAmount`.
- Produces (Task 7 kullanır): form state alanı `bool _isVariableAmount`; anahtar widget'ı `SwitchListTile(key: Key('variable-switch'), title: Text('Tutar her ay değişiyor'))`; tutar alanı `Key('amount-field')`.

- [ ] **Step 1: Failing testler** (`form_flow_test.dart`, mevcut `pumpApp` + sahte repository deseni)
  - `'anahtar açılınca tutar alanı gizlenir ve tutarsız kaydedilir'` — ad yaz, anahtarı aç, `find.byKey(Key('amount-field'))` yok, kaydet → kaydedilen kayıt `isVariableAmount == true`, `amount == 0`.
  - `'değişken kayıt düzenlenirken anahtar açık gelir'`.
  - `'değişken kayıtta anahtar kapatılınca tutar boş gelir ve tutar istenir'` — tutar alanı metni `''`, kaydet → `Geçerli bir tutar gir`.
- [ ] **Step 2:** → FAIL.
- [ ] **Step 3:** Anahtar tutar/para birimi satırının hemen üstünde; açıkken o satır gizlenir. `initState`'te değişken kayıt için `_amountController` boş başlar (bugün `amount.toString()` yazıyor). `_persist` değişkense `amount: 0` yazar ve `_parseAmount` çağırmaz.
- [ ] **Step 4:** `flutter test` → PASS.
- [ ] **Step 5:** Commit: `feat: formda tutar her ay değişiyor seçeneği eklendi`

### Task 5: Fatura metni ayrıştırıcı (saf Dart)

**Files:**
- Create: `lib/features/scan/domain/scanned_bill.dart`
- Create: `lib/features/scan/domain/known_services.dart`
- Create: `lib/features/scan/domain/bill_parser.dart`
- Test: `test/features/scan/bill_parser_test.dart`

**Interfaces:**
- Produces:
  ```dart
  class ScannedBill {
    final String? name, category, website, currency; // currency: 'TRY'|'USD'|'EUR'
    final double? amount;
    final DateTime? date;            // yalnızca gün (saat 00:00)
    final BillingPeriod? period;     // bulunamazsa null (form varsayılanı aylık)
    final bool variableAmount;       // değişken kurum faturası eşleştiyse true
    bool get isEmpty => name == null && amount == null && date == null;
  }
  enum ServiceKind { platform, fixedBill, variableBill }
  class KnownService { final String name; final List<String> aliases; final String category; final String website; final ServiceKind kind; }
  const List<KnownService> knownServices;
  ScannedBill parseBill(String text);
  ```
- `knownServices` içeriği (spec'ten): platform — Netflix (Eğlence, netflix.com), Spotify (Müzik, spotify.com), YouTube Premium (takma ad `youtube`; Eğlence, youtube.com), Amazon Prime (takma adlar `prime video`, `amazon`; Eğlence, amazon.com.tr), Hepsiburada Premium (takma ad `hepsiburada`; Diğer, hepsiburada.com), Trendyol (Diğer, trendyol.com), Disney+ (Eğlence, disneyplus.com), Exxen (Eğlence, exxen.com), TOD (Eğlence, tod.tv), Gain (Eğlence, gain.tv), Tabii (Eğlence, tabii.com); sabit fatura (Fatura) — Türk Telekom, Turkcell, Vodafone, Superonline; değişken fatura (Fatura) — Enerjisa, CK Enerji, İSKİ, ASKİ, İGDAŞ, Başkentgaz. Web siteleri uygulayıcının kararı olarak doğrulanabilir.

- [ ] **Step 1: Failing testler** — her biri gerçekçi çok satırlı örnek metinle:
  - Ad: `'Netflix makbuzu: ad, kategori ve site dolar'` → `name 'Netflix'`, `category 'Eğlence'`, `website 'netflix.com'`, `variableAmount false`. `'İGDAŞ faturası değişken işaretlenir'` (metin `IGDAS` büyük harf/katlanmış yazılsa da) → `category 'Fatura'`, `variableAmount true`. `'Turkcell faturası sabittir'` → `variableAmount false`. `'bilinmeyen servis ad boş'` → `name null`. Kelime sınırı: `'Netflixer'` eşleşmez.
  - Ad yedeği: knownServices eşleşmezse `brandCatalog` adları/takma adları metinde tam kelime olarak aranır (en uzun ad önce; 4 harften kısa adlar ve `apple` slug'ı hariç). Test: `'katalogdaki Duolingo bulunur'` → `name 'Duolingo'`, `category null`.
  - Tutar: `'Ödenecek Tutar: 1.234,56 TL'` → `1234.56`, `'TRY'`. `'Toplam ₺229,99'` → `229.99`. `'Total: $9.99'` → `9.99`, `'USD'`. `'€ 4,99'` → `4.99`, `'EUR'`. `'229,99TL'` bitişik. Etiketsiz metinde birden çok para işaretli tutar → en büyüğü. `'Abone No: 4412345678'` ve tarihler tutar sayılmaz (para birimi işareti olmayan sayı yalnızca etiketli satırda kabul edilir; o zaman para birimi `'TRY'` varsayılır).
  - Tarih: `'Son Ödeme Tarihi: 25.12.2026'` → `DateTime(2026,12,25)`; etiketli tarih etiketsizden önce gelir. `'Renews on Dec 17, 2026'`, `'Yenileme tarihi: 17 Aralık 2026'`, `'17/01/2027'`. `'31.02.2026'` atlanır, sonraki geçerli tarih alınır.
  - Dönem: `'Yıllık plan'`/`'annual'` → yearly; `'weekly'` → weekly; yoksa `null`.
  - `'boş metin isEmpty'` → `parseBill('').isEmpty` true.
- [ ] **Step 2:** `flutter test test/features/scan/bill_parser_test.dart` → FAIL.
- [ ] **Step 3:** Uygula. Eşleştirme mevcut `normalizeName` ile katlanmış metin üzerinde kelime sınırlı yapılır. Etiket listeleri (spec): tutar — `ödenecek tutar`, `fatura tutarı`, `toplam`, `tutar`, `total`, `amount`; tarih — `son ödeme tarihi`, `yenileme tarihi`, `sonraki ödeme`, `next billing`, `renews on`. Sayı biçimi: son ayraç virgülse Türkçe, noktaysa ve ardından 2 hane varsa İngilizce.
- [ ] **Step 4:** → PASS.
- [ ] **Step 5:** Commit: `feat: fatura metninden ad, tutar, tarih ve dönem çıkaran parser eklendi`

### Task 6: ML Kit tanıyıcı ve resim seçici provider'ları

**Files:**
- Modify: `pubspec.yaml` (`google_mlkit_text_recognition` — `flutter pub add` ile güncel sürüm)
- Modify: `ios/Runner/Info.plist` (`NSCameraUsageDescription`: `Faturanın fotoğrafını çekmek için kamera kullanılır.`; `NSPhotoLibraryUsageDescription` yoksa ekle)
- Create: `lib/features/scan/data/scan_providers.dart`

**Interfaces:**
- Produces:
  - `enum ScanSource { camera, gallery }`
  - `final billImagePickerProvider = Provider<Future<String?> Function(ScanSource)>` — `ImagePicker().pickImage(source: ..., maxWidth: 2000)`; vazgeçilirse `null`. (Logo için kullanılan 512 px OCR'a yetmez.)
  - `final textRecognizerProvider = Provider<Future<String> Function(String imagePath)>` — `TextRecognizer(script: TextRecognitionScript.latin)`, `processImage(InputImage.fromFilePath(path))`, `.text` döner, `finally` içinde `close()`.

- [ ] **Step 1:** Paketi ekle, Info.plist'i güncelle, provider'ları yaz.
- [ ] **Step 2:** `flutter analyze` temiz; `flutter build apk --debug` başarılı (ML Kit minSdk uyumu — hata verirse `android/app/build.gradle.kts` içinde `minSdk = 21`'in altında olmadığı doğrulanır).
- [ ] **Step 3:** `flutter test` → PASS (mevcut testler bozulmadı).
- [ ] **Step 4:** Commit: `feat: ML Kit metin tanıma ve fatura için resim seçici provider'ları eklendi`

### Task 7: Formda "📷 Faturayı tara"

**Files:**
- Modify: `lib/features/subscriptions/presentation/subscription_form_page.dart`
- Test: Create `test/features/subscriptions/form_scan_test.dart`

**Interfaces:**
- Consumes: `billImagePickerProvider`, `textRecognizerProvider`, `ScanSource` (Task 6); `parseBill`, `ScannedBill` (Task 5); `_isVariableAmount`, `Key('variable-switch')`, `Key('amount-field')` (Task 4).
- Produces: buton `Key('scan-button')`; seçim sayfasında `Kamera` / `Galeri` öğeleri.

- [ ] **Step 1: Failing testler** — provider override: seçici sabit yol döner, tanıyıcı sabit metin döner.
  - `'tarama butonu yalnızca yeni kayıtta görünür'`.
  - `'Netflix makbuzu formu doldurur ve kontrol mesajı gösterir'` — Galeri seç → ad `Netflix`, tutar alanı `229,99`, para birimi dropdown'u `TRY`, kategori `Eğlence`, tarih alanı `formatDate(DateTime(2026,12,25))`, `find.text('Bilgileri kontrol et')` bir; kayıt yapılmamış (repository'de kayıt yok).
  - `'İGDAŞ faturası değişken anahtarını açar'` — anahtar açık, tutar alanı gizli.
  - `'bulunamayan alanlar kullanıcının yazdığını silmez'` — önce ad `Kira` yaz, yalnızca tutar içeren metinle tara → ad hâlâ `Kira`.
  - `'hiçbir şey bulunamazsa form değişmez'` → `Faturada bilgi bulamadım`.
  - `'seçimden vazgeçilince hiçbir şey olmaz'` — seçici `null` → mesaj yok, tanıyıcı çağrılmadı.
  - `'tanıyıcı hata atarsa çökmez ve buton yeniden kullanılır'` — tanıyıcı `throw` → `Faturada bilgi bulamadım`, ardından ikinci tarama çalışır.
- [ ] **Step 2:** `flutter test test/features/subscriptions/form_scan_test.dart` → FAIL.
- [ ] **Step 3:** Butonu avatarın altına, ad alanının üstüne koy (yalnızca `!_isEdit`). Dokununca alt sayfa: `Kamera` / `Galeri`. Okuma sürerken buton yerine `CircularProgressIndicator`, ikinci basış yok sayılır. `ScannedBill` uygulama kuralları: yalnızca `null` olmayan alanlar yazılır; ad yazılınca `_onNameChanged` akışı (web sitesi tahmini) bozulmaz, `website` geldiyse `_websiteController`'a yazılır ve `_websiteEdited = true`; `variableAmount` true ise anahtar açılır ve tutar varsa yine tutar alanına yazılır; `date` → `_startDate`. Para birimi ve kategori dropdown'ları `initialValue` kullandığı için değer programla değişince yeniden kurulmaları gerekir (ör. `key: ValueKey(_currency)` / `ValueKey(_category)`); kategori `_categories` içinde değilse yazılmaz. Dolan alanların kısa vurgusu uygulayıcının kararı (ör. 2 sn renkli dolgu).
- [ ] **Step 4:** `flutter test` → PASS; `flutter analyze` temiz.
- [ ] **Step 5:** Commit: `feat: formda faturayı tara butonu, OCR ile alanlar doldurulur`

### Task 8: Cihazda doğrulama

- [ ] **Step 1:** `flutter run` ile Android cihaz/emülatörde: (a) değişken fatura ekle → kart, takvim ve özet doğru; (b) bir abonelik e-postasının ekran görüntüsünü galeriden tara; (c) kamerayla kağıt fatura tara. Sonuçları kullanıcıya bildir; ayrıştırıcının kaçırdığı gerçek bir metin varsa onu Task 5'e test olarak ekleyip düzelt.
