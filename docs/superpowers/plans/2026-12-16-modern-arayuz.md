# Modern Arayüz Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** WhenApp'i alt menülü, lacivert-mor gradyanlı, logolu ve animasyonlu modern bir arayüze taşımak; işlevler değişmeden.

**Architecture:** Renk/gradyan/aciliyet değerleri `AppColors` adlı bir `ThemeExtension`'da toplanır; alt menü go_router `StatefulShellRoute.indexedStack` ile kurulur. Abonelik görseli saf bir çözümleyici (`resolveAvatar`) ile seçilir; gömülü logolar Simple Icons SVG'leri, indirilen logolar ise arka planda sırayla çalışan `LogoSyncService` ile gelir. Animasyonlar Flutter yerleşik araçları + `animations` paketindeki `OpenContainer` ile yapılır.

**Tech Stack:** Flutter 3.50, Riverpod 3, go_router 18, drift 2.35, shared_preferences, yeni: `animations`, `flutter_svg`, `image_picker`, `http`.

**Spec:** `docs/superpowers/specs/2026-12-16-modern-arayuz-design.md`

## Global Constraints

- Ana renk `#1E1B4B`, indigo `#4F46E5`, mor `#8B5CF6`; ana gradyan bu üçü (135°). Açık zemin `#F6F5FB` civarı.
- Kart köşe yarıçapı 16–22, düğmeler 14–17. Animasyon süreleri 200–450 ms (onay işareti ~700 ms).
- `MediaQuery.disableAnimations` true ise animasyonlar atlanır/anında biter.
- Hiçbir ağ isteği, `logoLookupProvider` değeri `true` olmadan yapılmaz.
- Mevcut mantık testleri değiştirilmeden geçmeli; widget testleri arayüze göre güncellenebilir. Her task sonunda `flutter test` ve `flutter analyze` temiz.
- Import'lar mevcut kod gibi `package:material_ui/material_ui.dart` kullanır.
- Arayüz metinleri Türkçe.
- Commit mesajları: Türkçe yapı, İngilizce terimler, `Co-Authored-By` satırı YOK. Biçim: `feat: ...`, `fix: ...`, `refactor: ...`, `test: ...`.
- Yeni ortak widget'lar `lib/core/widgets/`, logo özelliği `lib/features/logos/{data,domain,presentation}` altında.

## Review Focus

1. **Birden çok para birimi** (TRY + USD) — toplam kartı her birini ayrı satırda saymalı, taşmamalı. → Task 3 testi.
2. **Çok uzun ad / büyük tutar** ("Amazon Prime Video Kanallar Paketi", ₺12.345,67) — kart taşma hatası (`RenderFlex overflowed`) vermemeli, ad `ellipsis` ile kesilmeli. → Task 3 testi.
3. **Diskten silinmiş görsel dosyası** (`iconPath` var ama dosya yok) — çökmeden bir sonraki kaynağa düşülmeli. → Task 6 testi.
4. **İnternet yok / servis hata döndürüyor** — kullanıcıya hata gösterilmez, aynı oturumda tekrar denenmez, diğer abonelikler işlenmeye devam eder. → Task 7 testi.
5. **Verisi olan v2 veritabanından yükseltme** — eski satırlar korunur, yeni alanlar null gelir. → Task 4 testi.

---

## Aşama 1 — Tema ve alt menü

### Task 1: AppColors ve yeni tema

**Files:**
- Create: `lib/app/app_colors.dart`
- Modify: `lib/app/theme.dart`
- Test: `test/app/app_colors_test.dart`

**Interfaces:**
- Produces:
  - `enum Urgency { near, mid, far }`
  - `Urgency urgencyFor(int daysLeft)` — `daysLeft <= 3` → near, `4..7` → mid, `> 7` → far.
  - `class AppColors extends ThemeExtension<AppColors>` alanları: `LinearGradient primaryGradient`, `Color surfaceCard`, `List<BoxShadow> cardShadow`, `Color urgencyBg(Urgency)`, `Color urgencyFg(Urgency)` (metot), `copyWith`, `lerp`.
  - `extension AppColorsX on BuildContext { AppColors get appColors; }`
  - `AppColors.light`, `AppColors.dark` statik sabitleri; `AppTheme.light/dark` bunları `extensions:` ile ekler.

- [ ] **Step 1: Failing test yaz**

```dart
test('urgencyFor eşikleri', () {
  expect(urgencyFor(0), Urgency.near);
  expect(urgencyFor(3), Urgency.near);
  expect(urgencyFor(4), Urgency.mid);
  expect(urgencyFor(7), Urgency.mid);
  expect(urgencyFor(8), Urgency.far);
});
test('her iki temada AppColors var ve gradyan 3 renkli', () {
  for (final t in [AppTheme.light, AppTheme.dark]) {
    final c = t.extension<AppColors>()!;
    expect(c.primaryGradient.colors, const [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF8B5CF6)]);
  }
});
test('açık tema zemini açık, koyu tema zemini koyu', () {
  expect(AppTheme.light.scaffoldBackgroundColor.computeLuminance(), greaterThan(0.8));
  expect(AppTheme.dark.scaffoldBackgroundColor.computeLuminance(), lessThan(0.1));
});
```

- [ ] **Step 2:** `flutter test test/app/app_colors_test.dart` → FAIL (`app_colors.dart` yok).
- [ ] **Step 3:** `app_colors.dart`'ı yaz; `theme.dart`'ta `scaffoldBackgroundColor` (açık `#F6F5FB`, koyu `#0E0B24` civarı), kart teması (yarıçap 20, elevation 0), `NavigationBarTheme`, `InputDecorationTheme` (dolgu, yarıçap 14, kenarlıksız), `ChipTheme` (yarıçap 12) ve `extensions: [AppColors.light|dark]` ekle. Aciliyet: near gül tonu (`#FFE4E6`/`#E11D48`), mid turuncu (`#FFEDD5`/`#C2410C`), far indigo (`#EEF2FF`/`#4F46E5`); koyu temada aynı tonların %20 opak zemini + açık yazı.
- [ ] **Step 4:** `flutter test` → hepsi PASS.
- [ ] **Step 5: Commit** — `feat: AppColors theme extension ve yeni light/dark tema eklendi`

### Task 2: Alt menü (StatefulShellRoute) ve debug düğmesinin Ayarlar'a taşınması

**Files:**
- Create: `lib/app/app_shell.dart`
- Modify: `lib/app/router.dart`, `lib/features/subscriptions/presentation/home_page.dart`, `lib/features/settings/presentation/settings_page.dart`, `lib/features/calendar/presentation/calendar_page.dart`, `lib/features/stats/presentation/stats_page.dart`
- Test: `test/app/app_shell_test.dart`, Modify: `test/widget_test.dart`, `test/features/calendar/calendar_page_test.dart`

**Interfaces:**
- Produces: `class AppShell extends StatelessWidget { AppShell({required StatefulNavigationShell navigationShell}) }`. Sekme sırası ve etiketleri: `Ana sayfa`, `Takvim`, `Özet`, `Ayarlar` (ikonlar: `home_rounded`, `calendar_month_rounded`, `pie_chart_rounded`, `settings_rounded`). Rotalar: `/`, `/calendar`, `/stats`, `/settings` shell içinde; `/form` shell dışında (`parentNavigatorKey: rootNavigatorKey`). `final rootNavigatorKey = GlobalKey<NavigatorState>();` `router.dart`'ta.
- Bu task'ta `NavigationBar` standart M3; yaylı vurgu Task 9'da gelir.
- Ana sayfa `AppBar` başlığı: `Merhaba 👋`. Calendar/Stats/Settings sayfalarında geri oku olmaz (`automaticallyImplyLeading: false`).
- Debug düğmesi: Ayarlar'da `kDebugMode` iken en altta `FilledButton.tonalIcon` (`Test bildirimi gönder`, min yükseklik 56).

- [ ] **Step 1: Failing test yaz** (`app_shell_test.dart`; override'lar `widget_test.dart`'taki gibi — ortak `pumpApp(tester, {List<Subscription> subs = const []})` yardımcısını `test/helpers/pump_app.dart` içine çıkar ve diğer widget testlerinde kullan)

```dart
testWidgets('alt menüde dört sekme var ve Ayarlar açılır', (tester) async {
  await pumpApp(tester);
  for (final l in ['Ana sayfa', 'Takvim', 'Özet', 'Ayarlar']) {
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text(l)), findsOneWidget);
  }
  await tester.tap(find.text('Ayarlar'));
  await tester.pumpAndSettle();
  expect(find.text('Hatırlatma zamanı'), findsOneWidget);
  expect(find.byType(FloatingActionButton), findsNothing);
});
testWidgets('ana sayfanın üst çubuğunda takvim/özet/ayar ikonu yok', (tester) async {
  await pumpApp(tester);
  expect(find.byTooltip('Takvim'), findsNothing);
  expect(find.byTooltip('Özet'), findsNothing);
  expect(find.text('Merhaba 👋'), findsOneWidget);
});
```

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Shell'i kur, sayfaları güncelle. `widget_test.dart`'ta `find.text('WhenApp')` → `find.text('Merhaba 👋')`; `calendar_page_test.dart`'ta `find.byIcon(Icons.calendar_month)` → `find.text('Takvim')` (NavigationBar içinden).
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz.
- [ ] **Step 5: Commit** — `feat: alt menü StatefulShellRoute ile eklendi, debug butonu ayarlara taşındı`

---

## Aşama 2 — Ana sayfa kartları

### Task 3: Gradyan toplam kartı ve abonelik kartları

**Files:**
- Create: `lib/features/subscriptions/domain/home_summary.dart`, `lib/features/subscriptions/presentation/widgets/summary_card.dart`, `lib/features/subscriptions/presentation/widgets/subscription_card.dart`, `lib/core/widgets/days_chip.dart`
- Modify: `lib/features/subscriptions/presentation/home_page.dart`
- Test: `test/features/subscriptions/home_summary_test.dart`, `test/features/subscriptions/home_page_test.dart`

**Interfaces:**
- Produces:
  - `class HomeSummary { final Map<String,double> monthlyTotals; final int activeCount; final int? nextInDays; }`
  - `HomeSummary buildHomeSummary(List<Subscription> all, DateTime now)` — aktifler üzerinden; `monthlyTotals` mevcut `summarize(list, c, now: now).monthlyTotal` ile; `nextInDays` = aktiflerin `nextPaymentDate(..., trialEnd:)` en yakınının bugüne gün farkı, aktif yoksa null.
  - `SummaryCard({required HomeSummary summary})` — metinler: `Aylık toplam`, `"${activeCount} aktif abonelik"`, nextInDays varsa `" · Sıradaki: ${daysLeftLabel(n)}"`.
  - `DaysChip({required int daysLeft})` — `daysLeftLabel` metni, renkleri `urgencyBg/Fg(urgencyFor(daysLeft))`.
  - `SubscriptionCard({required Subscription subscription, DateTime? nextDate, int? daysLeft, Widget? leading})` — mevcut `_SubscriptionTile` davranışını (Dismissible + onay diyaloğu, soluk duraklatılmış, deneme etiketi, onTap → form) taşır; `leading` verilmezse baş harfli yuvarlak kare (Task 6 bunu `SubscriptionAvatar` ile değiştirir). Ad `maxLines: 1, overflow: ellipsis`.
- Liste `Divider` kullanmaz; kartlar arası 8 px boşluk.

- [ ] **Step 1: Failing testler**

```dart
// home_summary_test.dart
test('aktif sayısı ve sıradaki gün', () {
  final now = DateTime(2026, 12, 16);
  final s = buildHomeSummary([
    sub(name: 'A', start: DateTime(2026, 1, 18)),               // aylık, 18 Ara → 2 gün
    sub(name: 'B', start: DateTime(2026, 1, 25)),
    sub(name: 'C', start: DateTime(2026, 1, 17), active: false),
  ], now);
  expect(s.activeCount, 2);
  expect(s.nextInDays, 2);
});
test('aktif yoksa nextInDays null', () {
  expect(buildHomeSummary([], DateTime(2026, 12, 16)).nextInDays, isNull);
});
test('para birimleri ayrı toplanır', () {
  final s = buildHomeSummary([sub(amount: 100, currency: 'TRY'), sub(amount: 10, currency: 'USD')], DateTime(2026, 12, 16));
  expect(s.monthlyTotals.keys.toSet(), {'TRY', 'USD'});
});
// home_page_test.dart (pumpApp ile)
testWidgets('kart ve özet görünür, Divider yok', (tester) async {
  await pumpApp(tester, subs: [netflixDue2Days, spotifyDue6Days]);
  expect(find.textContaining('2 aktif abonelik'), findsOneWidget);
  expect(find.byType(Divider), findsNothing);
  expect(find.byType(DaysChip), findsNWidgets(2));
});
testWidgets('iki para birimi ve uzun ad taşmaz', (tester) async {
  await pumpApp(tester, subs: [sub(name: 'Amazon Prime Video Kanallar Paketi Ultra', amount: 12345.67), sub(amount: 9.99, currency: 'USD')]);
  expect(tester.takeException(), isNull);
  expect(find.text(formatMoney(9.99, 'USD')), findsWidgets);
});
```
(`sub(...)` yardımcı fabrika test dosyasında tanımlanır.)

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula; `home_page.dart`'taki `_MonthlyTotalCard` ve `_SubscriptionTile` yeni widget'larla değiştirilir.
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz.
- [ ] **Step 5: Commit** — `feat: ana sayfa gradyan özet kartı ve abonelik kartları eklendi`

---

## Aşama 3 — Logolar ve fotoğraflar

### Task 4: Veritabanı v3 (iconPath, iconSource, website)

**Files:**
- Create: `lib/features/subscriptions/domain/icon_source.dart`
- Modify: `subscriptions_table.dart`, `app_database.dart` (+ `dart run build_runner build --delete-conflicting-outputs`), `subscription.dart`, `subscription_repository.dart`
- Test: `test/core/database/migration_test.dart`, Modify: `test/features/subscriptions/subscription_repository_test.dart`

**Interfaces:**
- Produces: `enum IconSource { gallery, downloaded }`; `Subscription` yeni alanlar `String? iconPath`, `IconSource? iconSource`, `String? website`; `copyWith`'e bunlar + `bool clearIcon = false` (iconPath ve iconSource'u birlikte null yapar). `toMap/fromMap` güncellenir. Tablo: `iconPath` text nullable, `iconSource` `textEnum<IconSource>().nullable()`, `website` text nullable. `schemaVersion => 3`, `if (from < 3)` üç `addColumn`.
- Repository: `Future<void> setIcon(int id, {required String? path, required IconSource? source})` (yalnızca bu iki sütunu yazar; form dışındaki arka plan servisi kullanır).

- [ ] **Step 1: Failing testler**

```dart
test('v2 veritabanı v3e yükselir, eski satır korunur', () async {
  final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
    raw.execute('''CREATE TABLE subscriptions (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
      amount REAL NOT NULL, currency TEXT NOT NULL DEFAULT 'TRY', period TEXT NOT NULL, start_date INTEGER NOT NULL,
      category TEXT NOT NULL DEFAULT 'Diğer', is_active INTEGER NOT NULL DEFAULT 1, trial_end_date INTEGER NULL)''');
    raw.execute("INSERT INTO subscriptions (name, amount, period, start_date) VALUES ('Netflix', 229.99, 'monthly', 1767139200)");
    raw.execute('PRAGMA user_version = 2');
  }));
  final list = await SubscriptionRepository(db).watchAll().first;
  expect(list.single.name, 'Netflix');
  expect(list.single.iconPath, isNull);
  expect(list.single.website, isNull);
  await db.close();
});
// repository testine:
test('ikon ve website kaydedilir, setIcon günceller, clearIcon temizler', () async { ... iconSource == IconSource.gallery ... setIcon(id, path: '/x.png', source: IconSource.downloaded) ... });
```
(v2 DDL'i `app_database.g.dart`'taki gerçek sütun adları/tipleriyle eşleştir; `start_date` drift'in varsayılan unix-saniye saklamasına göre.)

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula, kod üret.
- [ ] **Step 4:** `flutter test` → hepsi PASS.
- [ ] **Step 5: Commit** — `feat: veritabanı v3, abonelik için iconPath, iconSource ve website alanları eklendi`

### Task 5: Gömülü marka kataloğu (Simple Icons)

**Files:**
- Create: `lib/features/logos/domain/brand_catalog.dart`, `lib/features/logos/domain/text_normalize.dart`, `assets/logos/<slug>.svg` (50–60 adet), `assets/logos/LICENSE.md` (Simple Icons CC0 notu)
- Modify: `pubspec.yaml` (`flutter_svg`, `assets: - assets/logos/`)
- Test: `test/features/logos/brand_catalog_test.dart`

**Interfaces:**
- Produces:
  - `String normalizeName(String s)` — küçük harf, Türkçe katlama (`ı→i, İ→i, ş→s, ğ→g, ü→u, ö→o, ç→c`), `+`→`plus`, harf/rakam dışı her şey silinir.
  - `class Brand { final String slug, name; final List<String> aliases; final Color color; String get asset => 'assets/logos/$slug.svg'; }`
  - `const List<Brand> brandCatalog`
  - `Brand? matchBrand(String subscriptionName)` — önce tam eşleşme (normalize ad == normalize name/alias), yoksa normalize adın bir brand name/alias ile **başlaması** (en uzun eşleşen kazanır; böylece "YouTube Premium" → youtube, "Disney+ Hotstar" → disneyplus).
- SVG kaynağı: `https://cdn.jsdelivr.net/npm/simple-icons@latest/icons/<slug>.svg`, renk: aynı paketteki `data/simple-icons.json` `hex`. Simple Icons'ta olmayan marka listeye alınmaz. Türkiye'de yaygın olanlar öncelikli (Netflix, Spotify, YouTube, Disney+, Amazon Prime, Exxen, BluTV, Gain, iCloud, Google One, ChatGPT/OpenAI, Apple Music, Apple TV, Deezer, Tidal, Twitch, Discord, Xbox, PlayStation, Steam, Nintendo, Adobe, Microsoft 365, Dropbox, Notion, Canva, Figma, Duolingo, LinkedIn, X, Telegram, Medium, Patreon, GitHub, Proton, NordVPN, Udemy, Coursera, Audible, Crunchyroll, HBO Max, Paramount+, Mubi vb. — hangileri bulunuyorsa).

- [ ] **Step 1: Failing testler**

```dart
test('eşleştirme', () {
  expect(matchBrand('Netflix')?.slug, 'netflix');
  expect(matchBrand('NETFLİX')?.slug, 'netflix');
  expect(matchBrand('YouTube Premium')?.slug, 'youtube');
  expect(matchBrand('disney+')?.slug, 'disneyplus');
  expect(matchBrand('Kira'), isNull);
  expect(matchBrand(''), isNull);
});
test('katalog 50-60 marka, slug tekil, her asset dosyası var', () {
  expect(brandCatalog.length, inInclusiveRange(50, 60));
  expect(brandCatalog.map((b) => b.slug).toSet().length, brandCatalog.length);
  for (final b in brandCatalog) { expect(File(b.asset).existsSync(), isTrue, reason: b.slug); }
});
test('normalizeName', () {
  expect(normalizeName('Gain Medya Ş.'), 'gainmedyas');
  expect(normalizeName('Apple TV+'), 'appletvplus');
});
```
(Katalogda bulunmayan bir slug test ediliyorsa — ör. `disneyplus` Simple Icons'ta yoksa — testi katalogda olan bir `+` markasıyla değiştir.)

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** SVG'leri indir, kataloğu yaz.
- [ ] **Step 4:** `flutter test` → PASS.
- [ ] **Step 5: Commit** — `feat: Simple Icons tabanlı gömülü marka logo kataloğu eklendi`

### Task 6: SubscriptionAvatar ve öncelik çözümleyici

**Files:**
- Create: `lib/features/logos/domain/avatar_source.dart`, `lib/features/logos/presentation/subscription_avatar.dart`
- Modify: `subscription_card.dart` (varsayılan leading → `SubscriptionAvatar`), `calendar_page.dart` (`CircleAvatar` → `SubscriptionAvatar`)
- Test: `test/features/logos/avatar_source_test.dart`, `test/features/logos/subscription_avatar_test.dart`

**Interfaces:**
- Produces:
  - `sealed class AvatarSource` → `GalleryAvatar(String path)`, `BrandAvatar(Brand brand)`, `DownloadedAvatar(String path)`, `InitialAvatar(String letter, Color color)`.
  - `AvatarSource resolveAvatar(Subscription s, {bool Function(String path) fileExists = _defaultExists})` — sıra: `iconSource == gallery` ve dosya var → Gallery; `matchBrand(s.name)` → Brand; `iconSource == downloaded` ve dosya var → Downloaded; aksi halde Initial (baş harf büyük, renk ad hash'inden sabit 8'li palet).
  - `SubscriptionAvatar({required Subscription subscription, double size = 44})` — yuvarlak kare (yarıçap `size*0.3`); Brand: marka renginde kutu + beyaz SVG (`ColorFilter.mode(white, srcIn)`, `size*0.55`); dosyalar `Image.file(fit: cover, errorBuilder → InitialAvatar)`. Hero etiketi burada değil, Task 10'da.

- [ ] **Step 1: Failing testler**

```dart
Subscription s0(String name, {String? path, IconSource? src}) => ...;
test('galeri her şeyi yener', () => expect(resolveAvatar(s0('Netflix', path: '/g.png', src: IconSource.gallery), fileExists: (_) => true), isA<GalleryAvatar>()));
test('marka indirilmişi yener', () => expect(resolveAvatar(s0('Netflix', path: '/d.png', src: IconSource.downloaded), fileExists: (_) => true), isA<BrandAvatar>()));
test('eşleşme yoksa indirilmiş', () => expect(resolveAvatar(s0('Benim Servis', path: '/d.png', src: IconSource.downloaded), fileExists: (_) => true), isA<DownloadedAvatar>()));
test('dosya silinmişse sonraki kaynağa düşer', () {
  expect(resolveAvatar(s0('Netflix', path: '/yok.png', src: IconSource.gallery), fileExists: (_) => false), isA<BrandAvatar>());
  expect(resolveAvatar(s0('Benim', path: '/yok.png', src: IconSource.downloaded), fileExists: (_) => false), isA<InitialAvatar>());
});
test('baş harf rengi aynı adda sabit', () { ... iki çağrı aynı Color ... });
// widget: SubscriptionAvatar Netflix için SvgPicture çizer, 'Kira' için 'K' metni.
```

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula.
- [ ] **Step 4:** `flutter test` → PASS.
- [ ] **Step 5: Commit** — `feat: abonelik avatarı logo, fotoğraf ve baş harf önceliğiyle eklendi`

### Task 7: İzinli internetten logo — tercih, alan adı tahmini, arka plan senkronu

**Files:**
- Create: `lib/features/logos/domain/domain_guess.dart`, `lib/features/logos/data/logo_fetcher.dart`, `lib/features/logos/data/icon_storage.dart`, `lib/features/logos/data/logo_sync_service.dart`, `lib/features/logos/data/logo_providers.dart`
- Modify: `settings_providers.dart`, `lib/app/app.dart` (`ref.watch(logoSyncProvider)`), `android/app/src/main/AndroidManifest.xml` (`<uses-permission android:name="android.permission.INTERNET"/>`), `pubspec.yaml` (`http`)
- Test: `test/features/logos/domain_guess_test.dart`, `test/features/logos/logo_sync_service_test.dart`, `test/features/settings/logo_lookup_test.dart`

**Interfaces:**
- Produces:
  - `String? guessDomain(String name)` — `normalizeName(name)` boşsa null, değilse `'$n.com'`.
  - `class LogoLookupNotifier extends Notifier<bool?>` (anahtar `'logo_lookup'`; null = karar verilmedi) + `Future<void> set(bool v)`; `final logoLookupProvider`.
  - `abstract class LogoFetcher { Future<Uint8List?> fetch(String domain); }` ve `HttpLogoFetcher(http.Client)` — `https://www.google.com/s2/favicons?domain=$domain&sz=128`, 200 dışı veya boş gövde → null, istisna → null, 10 sn zaman aşımı.
  - `class IconStorage { IconStorage(Future<Directory> Function() dir); Future<String> saveBytes(int subId, Uint8List bytes, {required String ext}); Future<String> copyFile(int subId, String sourcePath); Future<void> delete(String? path); }` — dosyalar `<docs>/icons/sub_<id>_<timestamp>.<ext>`.
  - `class LogoSyncService { LogoSyncService({required LogoFetcher fetcher, required IconStorage storage, required SubscriptionRepository repo}); Future<void> syncMissing(List<Subscription> subs); }` — aday: `id != null`, `iconPath == null`, `matchBrand(name) == null`, domain (`website ?? guessDomain(name)`) != null, bu oturumda başarısız olmamış. Adaylar **sırayla** işlenir; başarı → `storage.saveBytes` + `repo.setIcon(id, path:, source: downloaded)`; null → oturum içi `failed` kümesine eklenir. Aynı anda ikinci `syncMissing` çağrısı çalışan varsa kuyruğa alınmaz, döner (yeniden giriş koruması).
  - `final logoSyncProvider = Provider<void>` — `logoLookupProvider == true` iken `subscriptionsProvider`'ı `fireImmediately` dinler ve `syncMissing` çağırır (`reminderSyncProvider` deseni). Böylece ilk "Evet", anahtar açılması ve uygulama açılışı toplu indirmeyi tetikler.

- [ ] **Step 1: Failing testler**

```dart
test('guessDomain', () {
  expect(guessDomain('Exxen'), 'exxen.com');
  expect(guessDomain('Tod TV'), 'todtv.com');
  expect(guessDomain('Şahin Çiçek'), 'sahincicek.com');
  expect(guessDomain('  !! '), isNull);
});
// logo_sync_service_test.dart: FakeFetcher (çağrı sırasını ve eşzamanlılığı kaydeder), bellek-içi AppDatabase, geçici dizinli IconStorage
test('marka eşleşeni ve ikonu olanı atlar, eksikleri sırayla indirir', () async {
  // subs: Netflix (marka), Kendi1 (iconPath dolu), Kendi2, Kendi3
  await service.syncMissing(subs);
  expect(fetcher.domains, ['kendi2.com', 'kendi3.com']);
  expect(fetcher.maxConcurrent, 1);
  final list = await repo.watchAll().first;
  expect(list.firstWhere((s) => s.name == 'Kendi2').iconSource, IconSource.downloaded);
});
test('website varsa tahmin yerine o kullanılır', () async { ... website: 'ornek.com.tr' → fetcher.domains == ['ornek.com.tr'] ... });
test('hata/ağ yok: diğerleri işlenir, aynı oturumda tekrar denenmez', () async {
  fetcher.failFor = {'kendi2.com'};
  await service.syncMissing(subs);
  await service.syncMissing(subs);
  expect(fetcher.domains.where((d) => d == 'kendi2.com').length, 1);
  expect(fetcher.domains, contains('kendi3.com'));
});
// logo_lookup_test.dart
test('varsayılan null, set kalıcı', () async { ... null → set(true) → prefs.getBool('logo_lookup') == true ... });
test('izin yokken senkron hiç fetch çağırmaz', () async { /* ProviderContainer, logoLookup null, logoSyncProvider okunur → fetcher.domains boş */ });
```

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula (`logoFetcherProvider`, `iconStorageProvider`, `logoSyncServiceProvider` testte override edilebilir olmalı; mevcut widget test yardımcısı `pumpApp` fetcher'ı sahte ile override eder).
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz.
- [ ] **Step 5: Commit** — `feat: izinli internetten logo indirme ve arka plan senkronu eklendi`

### Task 8: Formda görsel seçimi, izin sorusu, web sitesi alanı; Ayarlar anahtarı; silmede dosya temizliği

**Files:**
- Modify: `subscription_form_page.dart`, `settings_page.dart`, `subscription_card.dart` (silmede `iconStorage.delete(s.iconPath)`), `pubspec.yaml` (`image_picker`)
- Test: `test/features/subscriptions/form_icon_test.dart`, `test/features/settings/settings_page_test.dart`

**Interfaces:**
- Consumes: Task 4 alanları, `matchBrand`, `guessDomain`, `logoLookupProvider`, `IconStorage`, `SubscriptionAvatar`.
- Produces:
  - Form başında 88 px `SubscriptionAvatar` (form state'inden geçici bir `Subscription` ile; ad yazıldıkça canlı güncellenir). Dokununca alt sayfa: `Galeriden seç`, `Logoyu kullan` (yalnızca galeri fotoğrafı varken), `Kaldır` (yalnızca galeri fotoğrafı varken). `Logoyu kullan` ve `Kaldır` ikisi de galeri fotoğrafını kaldırır; dosya **kayıtta** silinir (vazgeçilirse dosya kalır).
  - Görsel seçici soyutlaması: `final imagePickerProvider = Provider<Future<String?> Function()>` (varsayılan `ImagePicker().pickImage(source: gallery, maxWidth: 512)` yolunu döner) — testte override edilir. Seçilen dosya kayıtta `IconStorage.copyFile` ile kopyalanır.
  - İzin sorusu: ad alanı odağı kaybedince **veya** `Kaydet`e basılınca (kayıttan önce), `logoLookupProvider == null` ve `matchBrand(ad) == null` ve ad boş değilse `AlertDialog`: başlık `Logo bulunsun mu?`, metin `Listede olmayan servislerin logosunu internetten bulayım mı?`, düğmeler `Hayır` / `Evet`. Oturum başına bir kez.
  - `Web sitesi` alanı (isteğe bağlı, `keyboardType: url`): `logoLookupProvider == true` ve `matchBrand(ad) == null` iken görünür; kullanıcı elle değiştirmediyse ad değiştikçe `guessDomain(ad)` ile doldurulur. Kayıtta `website` olarak saklanır. Düzenlemede website değiştiyse ve `iconSource == downloaded` ise `clearIcon: true` + eski dosya silinir (senkron yeniden indirir).
  - Ayarlar: `SwitchListTile` `İnternetten logo bul` / alt metin `Listede olmayan servislerin logosu internetten indirilir`; değer `logoLookupProvider == true`.

- [ ] **Step 1: Failing testler**

```dart
testWidgets('marka eşleşmeyen adda izin sorusu çıkar, Evet web sitesi alanını açar', (tester) async {
  await pumpForm(tester);                          // /form açık, logo_lookup yok
  await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Benim Servisim');
  await tester.tap(find.widgetWithText(TextFormField, 'Tutar'));   // odak kaybı
  await tester.pumpAndSettle();
  expect(find.text('Logo bulunsun mu?'), findsOneWidget);
  await tester.tap(find.text('Evet'));
  await tester.pumpAndSettle();
  expect(prefs.getBool('logo_lookup'), isTrue);
  expect(find.widgetWithText(TextFormField, 'Web sitesi'), findsOneWidget);
  expect(find.text('benimservisim.com'), findsOneWidget);
});
testWidgets('Netflix yazınca soru çıkmaz', ...);
testWidgets('Hayır sonrası tekrar sorulmaz ve web sitesi alanı yok', ...);
testWidgets('galeriden seçilen görsel kayıtta gallery olarak saklanır', (tester) async {
  // imagePickerProvider → geçici dosya yolu döner; kaydet → repo'daki iconSource == IconSource.gallery, iconPath dosyası var
});
testWidgets('ayarlar anahtarı tercihi değiştirir', ...);
```

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula.
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz.
- [ ] **Step 5: Commit** — `feat: formda görsel seçimi, logo izni ve web sitesi alanı eklendi`

---

## Aşama 4 — Animasyonlar

### Task 9: Sıralı belirme, sayan toplam, dokunma çökmesi, yaylı alt menü

**Files:**
- Create: `lib/core/widgets/staggered_entrance.dart`, `lib/core/widgets/animated_money.dart`, `lib/core/widgets/pressable_scale.dart`, `lib/app/app_nav_bar.dart`
- Modify: `home_page.dart`, `summary_card.dart`, `subscription_card.dart`, `app_shell.dart`
- Test: `test/core/widgets/animations_test.dart`, Modify: `test/app/app_shell_test.dart`

**Interfaces:**
- Produces:
  - `StaggeredEntrance({required int index, required Widget child, required bool play})` — `play` true iken 300 ms, `index * 50 ms` gecikme, 24 px alttan kayma + opaklık; `play` false veya animasyonlar kapalıysa doğrudan child. Ana sayfa `_HomePageState` içinde `bool _entrancePlayed` tutar; ilk veri gelişinde true çalar, sonra false (yeniden çizimde oynamaz).
  - `AnimatedMoney({required double value, required String currency, TextStyle? style})` — `TweenAnimationBuilder<double>`; ilk değer 0'dan, sonra eskiden yeniye, 450 ms, `formatMoney` ile.
  - `PressableScale({required Widget child, VoidCallback? onTap})` — basılıyken 0.96, 120 ms.
  - `AppNavBar({required int currentIndex, required ValueChanged<int> onTap})` — 4 öğe (Task 2 etiket/ikonları), seçili hap vurgusu `AnimatedAlign` + `Curves.easeOutBack` 350 ms, seçili ikon `AnimatedScale` 1.15. `NavigationBar` yerine geçer; Task 2 testleri `find.byType(NavigationBar)` yerine `find.byType(AppNavBar)` kullanacak şekilde güncellenir.

- [ ] **Step 1: Failing testler**

```dart
testWidgets('AnimatedMoney son değeri gösterir', (tester) async {
  await tester.pumpWidget(wrap(const AnimatedMoney(value: 1284.90, currency: 'TRY')));
  await tester.pumpAndSettle();
  expect(find.text(formatMoney(1284.90, 'TRY')), findsOneWidget);
});
testWidgets('animasyonlar kapalıyken AnimatedMoney ilk karede sonuç', (tester) async {
  await tester.pumpWidget(wrap(const AnimatedMoney(value: 50, currency: 'TRY'), disableAnimations: true));
  expect(find.text(formatMoney(50, 'TRY')), findsOneWidget);
});
testWidgets('StaggeredEntrance play:false ilk karede tam görünür', (tester) async {
  await tester.pumpWidget(wrap(const StaggeredEntrance(index: 3, play: false, child: Text('x'))));
  expect(tester.widget<Opacity>(find.ancestor(of: find.text('x'), matching: find.byType(Opacity)).first).opacity, 1);
});
testWidgets('PressableScale basılıyken küçülür', ...); // gesture down → pump(200ms) → Transform scale ≈0.96
```
(`wrap(child, {bool disableAnimations = false})` → `MaterialApp(home: MediaQuery(data: MediaQueryData(disableAnimations: ...), child: Scaffold(body: child)))`. Opaklık `FadeTransition` ile yapılıyorsa testi `FadeTransition.opacity.value`'ya göre yaz.)

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula, ana sayfa ve shell'e bağla.
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz.
- [ ] **Step 5: Commit** — `feat: liste, toplam, kart ve alt menü animasyonları eklendi`

### Task 10: Logo Hero, canlı kaydırarak silme, "+" → form dönüşümü, kayıt onay işareti

**Files:**
- Create: `lib/core/widgets/success_check.dart`
- Modify: `subscription_avatar.dart` (isteğe bağlı `heroTag`), `subscription_card.dart`, `home_page.dart`, `subscription_form_page.dart`, `pubspec.yaml` (`animations`)
- Test: `test/features/subscriptions/form_flow_test.dart`

**Interfaces:**
- Produces:
  - `SubscriptionAvatar(heroTag: 'avatar-${s.id}')` hem kartta hem form başında (düzenleme). Yeni abonelikte Hero yok.
  - Silme: `Dismissible.onUpdate` ilerlemesiyle çöp ikonu `Transform.scale(0.6 + 0.65 * progress)` (sınır 1.25), zemin `urgencyBg(near)`. Onay diyaloğu kalır.
  - FAB: `OpenContainer` (`closedShape` yarıçap 17, gradyan dolgu, `openBuilder` → `SubscriptionFormPage()`, `transitionDuration` 400 ms). Düzenleme `context.push('/form', extra: s)` olarak kalır.
  - `Future<void> showSuccessCheck(BuildContext context)` — ortada 96 px yeşil daire + çizilen tik (`CustomPainter`, 700 ms), bitince kendini kapatır; animasyonlar kapalıysa 0 ms. Form `_save` kayıttan sonra `await showSuccessCheck(context)` sonra kapanır (OpenContainer içindeyse `Navigator.pop`, rota ise `context.pop` — ikisi de `Navigator.of(context).pop()` ile ortaklaşır). Logo indirmesi beklenmez.

- [ ] **Step 1: Failing testler**

```dart
testWidgets('FAB yeni abonelik formunu açar', (tester) async {
  await pumpApp(tester);
  await tester.tap(find.byType(FloatingActionButton).hitTestable().first); // veya OpenContainer'ın kapalı halindeki '+' ikonu
  await tester.pumpAndSettle();
  expect(find.text('Yeni abonelik'), findsOneWidget);
});
testWidgets('kaydedince onay işareti görünür, sonra form kapanır', (tester) async {
  // formu doldur: 'Netflix', '229,99' → 'Ekle'
  await tester.pump(const Duration(milliseconds: 200));
  expect(find.byKey(const Key('success-check')), findsOneWidget);
  await tester.pumpAndSettle();
  expect(find.text('Yeni abonelik'), findsNothing);
  expect(find.text('Netflix'), findsOneWidget);
});
testWidgets('kaydırma ilerledikçe çöp ikonu büyür', ...); // drag -100 px → Transform.scale > 0.6
```
(Bu testte repository gerçek bellek-içi `AppDatabase` ile override edilir; `subscriptionsProvider` override edilmez.)

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula.
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz.
- [ ] **Step 5: Commit** — `feat: hero logo, animasyonlu silme, FAB dönüşümü ve kayıt onay animasyonu eklendi`

---

## Aşama 5 — Diğer ekranlar

### Task 11: Form, takvim, özet ve ayarların yeni dile uyarlanması

**Files:**
- Modify: `subscription_form_page.dart`, `calendar_page.dart`, `stats_page.dart`, `settings_page.dart`
- Test: Modify `test/features/calendar/calendar_page_test.dart`; Create `test/features/stats/stats_page_test.dart`

**Interfaces:**
- Consumes: `AppColors`, `SubscriptionAvatar`, `DaysChip`, `AnimatedMoney`, `PressableScale`.
- Yön (ayrıntı kurucuda): Form — alanlar `InputDecorationTheme`'den dolgu stilinde, tarih satırları kart görünümünde, "Ekle/Kaydet" tam genişlik gradyanlı düğme. Takvim — ay başlığı ve toplam gradyan kartta (`AnimatedMoney`), seçili gün indigo dolgu, ödeme günleri altında marka renkli nokta, gün listesi `SubscriptionCard` benzeri kartlar + `SubscriptionAvatar`. Özet — üst istatistikler kart, pasta grafiği A paletinden (indigo, mor, gül, turuncu, camgöbeği, yeşil) renklenir, kategori satırları kart. Ayarlar — "Bildirimler", "Logolar", (debug) "Geliştirici" başlıklı kart grupları. Mevcut tooltip'ler (`Sonraki ay`, `Önceki ay`) ve metinler (`Bu gün ödeme yok`) korunur.

- [ ] **Step 1: Failing test**

```dart
testWidgets('takvimde ödemesi olan gün seçilince avatar görünür', (tester) async {
  await pumpApp(tester, subs: [sub(name: 'Netflix', start: today)]);
  await tester.tap(find.text('Takvim'));
  await tester.pumpAndSettle();
  expect(find.byType(SubscriptionAvatar), findsWidgets);
  expect(tester.takeException(), isNull);
});
testWidgets('özet ekranı koyu temada da hatasız çizilir', (tester) async {
  await pumpApp(tester, subs: [...], themeMode: ThemeMode.dark);   // pumpApp'e platformBrightness parametresi ekle
  await tester.tap(find.text('Özet'));
  await tester.pumpAndSettle();
  expect(find.byType(PieChart), findsOneWidget);
  expect(tester.takeException(), isNull);
});
```

- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Uygula.
- [ ] **Step 4:** `flutter test` + `flutter analyze` → temiz; ek olarak `flutter build apk --debug` başarılı.
- [ ] **Step 5: Commit** — `feat: form, takvim, özet ve ayarlar yeni tasarıma uyarlandı`
