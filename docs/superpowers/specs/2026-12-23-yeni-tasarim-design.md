# WhenApp — Yeni Tasarım

Tarih: 2026-12-23
Durum: Onaylandı

## Amaç

Özellikleri değiştirmeden görünümü yenilemek. Ödeme zamanı ve tutar her ekranda ilk okunan bilgi olmalı.

## Yaklaşımlar

1. **Düz mavi, zamana göre gruplu liste (seçilen):** ui-ux-pro-max'in kişisel finans paletine dayanır. Okunaklı ve hızlıdır.
2. **Buzlu cam ve koyu zemin:** Skill'in ilk stil önerisi. Bulanıklık tutarların okunmasını ve düşük donanımda performansı zorlaştırdığı için elendi.
3. **Yalnızca renk değişimi:** En ucuzu, ancak ana sayfadaki yer sorununu ve tekrar eden vurguyu çözmez.

## Kararlar

- **Renk:** Gradyan yok. Ana renk `#1E40AF`. Yeşil yalnızca olumlu durumda, kırmızı ve turuncu yalnızca yaklaşan ödeme ve zamda kullanılır. Koyu tema `#0F172A` zeminli, `#192134` kartlıdır.
- **Yazı:** Plus Jakarta Sans uygulamaya gömülür. Tutarlarda eş genişlikli rakam (tabular figures) kullanılır.
- **Ana sayfa:** Toplam, arama ve kategoriler listeyle birlikte kayar. Aktif ödemeler "Bu hafta" (0–7 gün), "Bu ay" (aynı takvim ayının kalanı) ve "Daha sonra" olarak gruplanır. Boş grup gösterilmez. Duraklatılanlar en altta kalır.
- **Takvim:** Başlık sadeleşir, gün adları kesilmez.
- **Özet:** Aylık tutar öne çıkar, yıllık tutar ikincildir. Kategoriler tek listede toplanır.
- **Form, ekstre, ayarlar, kilit:** Alanlar bölümlenir, emoji yerine ikon kullanılır.

## Kısıtlar

- Metin karşıtlığı en az 4.5:1, dokunma alanı en az 48 dp.
- Hareketi azaltma ayarı ve büyük yazı ölçeği desteklenmeye devam eder.
- Alt menü yapısı, animasyonlar, uygulama ikonu ve açılış ekranı değişmez.

## Hedef dışı

Yeni özellik, veritabanı değişikliği ve hesaplama mantığı değişikliği.
