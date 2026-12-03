# WhenApp

Abonelik ve tekrarlayan ödemeleri takip eden, ödeme günlerini takvimde gösteren ve hatırlatma bildirimi gönderen Flutter uygulaması.

## Ekran görüntüleri

| Liste | Takvim | Özet | Ekleme |
|---|---|---|---|
| ![Liste](docs/screenshots/home.png) | ![Takvim](docs/screenshots/calendar.png) | ![Özet](docs/screenshots/stats.png) | ![Form](docs/screenshots/form.png) |

## Özellikler

- Haftalık, aylık ve yıllık abonelik ekleme, düzenleme ve silme
- Bir sonraki ödeme tarihi ve kalan gün hesabı (ay sonu ve artık yıl kuralları dahil)
- Aylık ödeme takvimi ve gün bazında liste
- Para birimine göre aylık/yıllık harcama özeti ve kategori grafiği
- Ödeme gününden önce yerel bildirim hatırlatması
- Açık ve koyu tema, Türkçe arayüz
- Veriler cihazda saklanır, internet gerekmez

## Teknolojiler

Flutter, Dart, Material 3, Riverpod, go_router, Drift (SQLite), table_calendar, fl_chart, flutter_local_notifications

## Mimari

Özellik bazlı (feature-first) klasör yapısı; her özellik `domain`, `data` ve `presentation` katmanlarına ayrılır.

- **domain:** Saf Dart; ödeme tarihi ve harcama hesapları burada, UI'dan bağımsız ve birim testli
- **data:** Drift veritabanı ve repository
- **presentation:** Ekranlar ve Riverpod provider'ları

```
lib/
  app/            # tema, router
  core/           # veritabanı, bildirim servisi, yardımcılar
  features/
    subscriptions/
    calendar/
    stats/
    notifications/
```

## Çalıştırma

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Testler: `flutter test`

## Yol haritası

- [ ] Ödeme geçmişi
- [ ] Yedekleme ve dışa aktarma
- [ ] Çoklu dil desteği