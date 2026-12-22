# WhenApp — Çoklu Dil ve Ülke Şablonları

Tarih: 2026-12-23
Durum: Onaylandı (Fransızca ve ülke şablonları kullanıcının isteğiyle eklendi)

## Amaç

Uygulama Ayarlar'dan seçilen dilde çalışsın; hazır şablonlar bu dillerin ülkelerindeki yaygın servisleri de içersin.

## Yaklaşımlar

1. **Flutter gen-l10n ve ARB dosyaları (seçilen):** Resmi araç. Eksik anahtar ve çoğul kuralları araçla denetlenir.
2. **Üçüncü taraf çeviri paketi:** Ek bağımlılık getirir, burada bir üstünlüğü yok.
3. **Elle yazılmış metin haritası:** Çoğul kurallarını ve denetimi baştan yazmayı gerektirir.

## Kararlar

- **Diller:** Türkçe, İngilizce, Almanca, İspanyolca, Fransızca. Varsayılan "Sistem dili"; desteklenmeyen sistem dilinde İngilizce.
- **Geçiş:** Anında uygulanır, saklanır. Planlı bildirimler yeni dilde yeniden kurulur.
- **Kategoriler:** Veritabanında Türkçe anahtarla kalır, yalnızca gösterirken çevrilir. Şema değişmez.
- **Biçimler:** Tarih, ay, para ve yüzde seçili dile göre yazılır.
- **Şablonlar:** Ülke filtresi Türkiye, ABD, Birleşik Krallık, Almanya, İspanya, Fransa ve "Tüm ülkeler". Açılışta dilin ülkesi seçilidir. İngilizcede bölge GB ise Birleşik Krallık, değilse ABD. Arama tüm ülkelerde yapılır, seçili ülke önce gelir.
- **Para birimi:** GBP eklenir. Yeni abonelikte varsayılan birim dilin ülkesinden gelir.
- **BluTV:** HBO Max'e dönüştüğü için şablonu HBO Max ile değiştirilir.

## Hedef dışı

Fatura tarama ve ekstre okumanın yabancı belgeleri tanıması, sağdan sola diller, kur çevirisi.
