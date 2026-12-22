# Yeni Tasarım Uygulama Planı

**Hedef:** Özellikleri değiştirmeden WhenApp'i düz mavi, zaman odaklı yeni görünüme geçirmek.

**Mimari:** Renk ve yazı kararları `lib/app` temasında toplanır, ekranlar temadan okur. Ana sayfa gruplaması saf Dart alan fonksiyonudur.

**Belge:** `docs/superpowers/specs/2026-12-23-yeni-tasarim-design.md`

## Genel kısıtlar

- Metin karşıtlığı en az 4.5:1, dokunma alanı en az 48 dp.
- Widget anahtarları, alt menü yapısı, animasyonlar ve hesaplamalar değişmez.
- İlgisiz koda ve biçimlendirmeye dokunulmaz.

## Gözden geçirme odağı

- Yıl veya ay sonunda gruplama: 31 Aralık'ta 3 Ocak "Bu hafta" olur.
- Büyük yazı ölçeğinde ve dar ekranda taşma.
- Çok para birimi ve uzun tutarlar.
- Klavye açıkken aramanın kaybolmaması ve sonuçsuz aramanın temizlenebilmesi.
- Koyu temada karşıtlık.

## Görevler

- [x] **1. Tema:** `assets/fonts/`, `pubspec.yaml`, `lib/app/{theme,app_colors}.dart`, `lib/core/widgets/app_card.dart`. `primaryGradient` yerine `border`/`positive`, `GradientButton` yerine `PrimaryButton`. Test: karşıtlık oranları `test/app/app_colors_test.dart`.
- [x] **2. Ana sayfa:** `lib/features/subscriptions/domain/payment_group.dart` içinde `PaymentGroup paymentGroupFor(DateTime today, DateTime next)`; kaydırılan üst kısım ve grup başlıkları. Test: `payment_group_test.dart`, `home_page_test.dart`.
- [x] **3. Takvim ve özet:** `calendar_page.dart`, `stats_page.dart`. Test: gün adı yüksekliği, büyük yazı ölçeği.
- [x] **4. Form, ekstre, ayarlar, kilit:** bölümler ve ikonlar. Test: mevcut akış testleri yeni metinlerle geçer.
- [x] **5. Doğrulama:** analiz, tüm testler, açık ve koyu temada ekran görüntüsü.
