# WhenApp

Abonelikleri ve tekrarlayan faturaları takip eden, ödeme günlerini takvimde gösteren, harcama özeti ile zam geçmişi sunan, OCR ve PDF ekstre ayrıştırma destekli, beş dilde kullanılabilen Flutter uygulaması.

## Ekran görüntüleri

Görüntülerdeki abonelikler ve tutarlar örnektir.

### Ana ekranlar

| Ana sayfa | Takvim | Özet | Ayarlar |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home.jpg" width="210" alt="Ana sayfa"> | <img src="docs/screenshots/calendar.jpg" width="210" alt="Takvim"> | <img src="docs/screenshots/stats.jpg" width="210" alt="Özet"> | <img src="docs/screenshots/settings.jpg" width="210" alt="Ayarlar"> |

### Abonelik ekleme ve keşif

| Yeni abonelik | Şablondan seç | Ekstreden bul |
| :---: | :---: | :---: |
| <img src="docs/screenshots/form.jpg" width="210" alt="Yeni abonelik"> | <img src="docs/screenshots/templates.jpg" width="210" alt="Şablondan seç"> | <img src="docs/screenshots/statement_import.jpg" width="210" alt="Ekstreden bul"> |

### Görünüm ve veriler

| Açılış | Koyu tema | Yedekleme ve dışa aktarma |
| :---: | :---: | :---: |
| <img src="docs/screenshots/splash.jpg" width="210" alt="Açılış"> | <img src="docs/screenshots/dark.jpg" width="210" alt="Koyu tema"> | <img src="docs/screenshots/backup.jpg" width="210" alt="Yedekleme ve dışa aktarma"> |

### Bildirim

<img src="docs/screenshots/notification.jpg" width="420" alt="Servis logolu ödeme hatırlatması">

## Özellikler

### Abonelik ve fatura takibi
- Haftalık, aylık ve yıllık abonelik ekleme, düzenleme, duraklatma ve silme; arama ve kategori filtreleme
- **Zamana göre gruplu ana sayfa:** Ödemeler *Bu hafta*, *Bu ay* ve *Daha sonra* başlıkları altında, kalan gün bilgisiyle listelenir
- **Hızlı başlangıç şablonları:** Popüler servis ve kurum faturaları için tek dokunuşla formu dolduran hazır şablonlar; Türkiye, ABD, Birleşik Krallık, Almanya, İspanya ve Fransa için ülke filtresi
- **Değişken tutarlı faturalar:** Elektrik, su, doğalgaz gibi tutarı her ay değişen faturalar için *"Tutar her ay değişiyor"* seçeneği (sabit harcama toplamlarına ve istatistiklere dahil edilmez)
- **Deneme süresi (trial) takibi:** Deneme bitiş tarihi ekleme ve ödeme başlamadan önce hatırlatma alma
- **Fiyat geçmişi ve zam takibi:** Abonelik tutarı güncellendiğinde eski fiyatı otomatik kaydeder ve zamları takip eder

### Cihaz içi akıllı keşif (çevrimdışı)
- **Fotoğraftan fatura tarama (OCR):** Google ML Kit metin tanıma ile fatura/ekran görüntüsünden servis adı, tutar, tarih ve ödeme dönemini otomatik doldurma
- **PDF kredi kartı ekstresinden toplu abonelik bulma:** Banka ekstresi PDF'inden abonelikleri ve kurum faturalarını tamamen cihaz içinde ayrıştırma (dosya saklanmaz ve internete gönderilmez)

### Takvim, özet ve logolar
- Ay sonu, artık yıl ve yaz saati kurallarını dikkate alan sonraki ödeme tarihi ve kalan gün hesabı
- Aylık ödeme takvimi, aylık toplam görünümü ve seçili günün ödeme listesi
- Para birimine göre aylık/yıllık harcama özeti, kategori dağılımı grafiği ve aktif/deneme sayacı
- **Tek para biriminde toplam (isteğe bağlı):** TRY, USD, EUR ve GBP tutarlarını seçilen birime çevirir; kurlar Frankfurter servisinden alınır, bağlantı yoksa son kaydedilen kur kullanılır
- Simple Icons tabanlı gömülü marka logo kataloğu, galeriden özel görsel seçimi ve isteğe bağlı izinle internetten logo bulma

### Bildirimler, güvenlik ve görünüm
- Özelleştirilebilir ödeme hatırlatması (aynı gün, 1, 3 veya 7 gün önce sabah 09:00) ve deneme bitişi bildirimi (7, 3 ve 1 gün önce)
- **Logolu bildirimler:** Hatırlatmanın sağında ilgili servisin logosu, seçilen fotoğrafı ya da baş harfi görünür; uygulamaya özel bildirim sesi çalar
- **Aylık özet bildirimi:** Her ayın 1'inde sabah 09:00'da o ayki ödeme özetini gönderme
- **Biyometrik kilit:** Parmak izi, yüz tanıma veya cihaz ekran kilidi ile uygulama koruması
- Material 3 tasarımı, **Sistem / Açık / Koyu** tema seçimi ve akıcı animasyonlar
- **Beş dil:** Türkçe, İngilizce, Almanca, İspanyolca ve Fransızca; varsayılan olarak sistem dilini izler, tarih ve para biçimleri seçilen dile uyar

### Veriler ve yedekleme
- Tüm abonelikler cihazdaki yerel SQLite (Drift) veritabanında saklanır; internet yalnızca isteğe bağlı logo bulma ve kur çevirisi için kullanılır
- **Yedekleme ve geri yükleme:** Abonelikler, fiyat geçmişi ve görseller tek bir JSON dosyasına kaydedilir (dosya şifrelenmez); geri yükleme mevcut kayıtların yerine geçer ve önce onay ister
- **Excel için dışa aktarma:** Abonelik listesi CSV olarak kaydedilir

## Teknolojiler

Flutter, Dart, Material 3, Riverpod, go_router, Drift (SQLite, şema v5), table_calendar, fl_chart, flutter_local_notifications, google_mlkit_text_recognition, syncfusion_flutter_pdf, local_auth, shared_preferences, file_picker, http, intl, animations, flutter_svg

## Mimari

Özellik bazlı (feature-first) klasör yapısı; her özellik `domain`, `data` ve `presentation` katmanlarına ayrılır.

- **domain:** Saf Dart; ödeme tarihi, harcama özeti, fiyat değişimi, OCR/PDF ayrıştırma ve bildirim hesapları UI'dan bağımsız ve birim testlidir
- **data:** Drift veritabanı, repository, dosya/tercih ve cihaz servis sağlayıcıları
- **presentation:** Ekranlar, widget'lar ve Riverpod provider'ları

```text
lib/
  app/                  # tema, renk paleti, alt menü, router
  core/                 # veritabanı (Drift v5), bildirim servisi, yardımcılar, ortak widget'lar
  l10n/                 # beş dilin çevirileri (ARB) ve üretilen sınıflar
  features/
    subscriptions/      # abonelikler, şablonlar, fiyat geçmişi, ana sayfa ve form
    calendar/           # aylık ödeme takvimi
    stats/              # harcama özeti, kategori grafiği ve zam takibi
    scan/               # ML Kit OCR ile fatura tarama ve ayrıştırma
    statement_import/   # PDF kredi kartı ekstresinden abonelik keşfi
    logos/              # gömülü marka kataloğu, galeri görseli ve izinli logo indirme
    notifications/      # ödeme, deneme süresi ve aylık özet bildirimleri, bildirim logoları
    currency/           # döviz kurları ve tek para biriminde toplam
    backup/             # yedekleme, geri yükleme ve CSV dışa aktarma
    security/           # biyometrik kilit ve uygulama kilit ekranı
    settings/           # hatırlatma, tema, dil, para birimi, logo ve güvenlik ayarları
```

## Çalıştırma

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Testler:

```bash
flutter test
```

## Yol haritası

- [ ] Ödeme geçmişi
