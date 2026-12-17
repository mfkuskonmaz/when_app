# WhenApp — Fotoğraftan Fatura Okuma ve Tutarı Değişken Fatura

Tarih: 2026-12-17
Durum: Onaylandı (yaklaşım A)

Bu belge, kullanıcının istediği dört adımlık listenin **1. adımıdır**. Paylaş menüsü, biyometrik kilit ve aylık özet bildirimi sonraki adımlar. Kullanıcı "geç" demeden onlara başlanmaz.

## Amaç ve neden

Kullanıcı abonelikleri elle giriyor ve bundan kurtulmak istiyor. Uygulamayı çoğunlukla online platform abonelikleri (Netflix, Spotify, YouTube…) için kullanacak. Bunlar için tarayacağı şey çoğunlukla bir ekran görüntüsü olacak: abonelik onay e-postası, Google Play / App Store makbuzu ya da banka bildirimi.

Elektrik, doğalgaz gibi faturaların tutarı her ay değişiyor. Kullanıcı bunları tutar girmeden, sadece "fatura günü geldi" diye eklemek istiyor. Yaklaşan tarih ve kalan gün yine görünmeli.

## Hedefler

### Parça 1: Tutarı değişken fatura

- Formda **"Tutar her ay değişiyor"** anahtarı olur. Açıldığında tutar ve para birimi alanları gizlenir, tutar doğrulaması atlanır.
- Veritabanında `subscriptions` tablosuna `isVariableAmount` (bool, varsayılan `false`) sütunu eklenir. Şema 3'ten 4'e çıkar ve `addColumn` ile güncellenir. Değişken kayıtlarda `amount` 0 olarak saklanır.
- `Subscription` modeline `isVariableAmount` alanı eklenir (`copyWith`, `fromMap`/`toMap`, depo dönüşümleri dahil).
- Görünüm:
  - **Abonelik kartı:** Tutar yerine "Tutar değişken" yazar. Tarih ve kalan gün etiketi aynen kalır.
  - **Takvim:** Gün listesinde "Tutar değişken" yazar ve kayıt günün toplamına katılmaz.
  - **Özet kartı ve istatistikler:** Değişken kayıtlar aylık ve yıllık toplamlara ve kategori dağılımına katılmaz.
  - **Ödeme bildirimi:** Gövde metninde tutar yerine "Fatura günü" yazar (ör. "Fatura günü · yarın"). Deneme süresi bildirimi tutar içerdiği için değişken kayıtlarda tutarsız bir metin kullanır.
- Kart, takvim, özet, istatistik ve bildirim için "değişken kayıtta 0 ₺ görünmez, toplama katılmaz" testleri yazılır.

### Parça 2: Fotoğraftan okuma (OCR)

- Yeni abonelik formunun en üstünde **"📷 Faturayı tara"** butonu olur. Düzenleme modunda bu buton görünmez.
- Butona dokununca "Kamera / Galeri" seçimi çıkar. İkisi de mevcut `image_picker` paketiyle yapılır.
- Metin, **Google ML Kit Text Recognition** (`google_mlkit_text_recognition`, Latin yazı) ile tamamen cihazda okunur. İnternet kullanılmaz, fotoğraf saklanmaz ve hiçbir yere gönderilmez.
- Okunan metin, Flutter'dan bağımsız ve saf Dart ile yazılmış bir **ayrıştırıcıya** verilir. Ayrıştırıcı testlerle geliştirilir ve şunları çıkarır:
  - **Ad:** Metin mevcut `brandCatalog` (ad + takma adlar, mevcut kelime sınırı eşleştirmesi) ile karşılaştırılır. Ayrıca taramaya özel bir **"bilinen servisler"** listesi tutulur. Her kayıtta ad, takma adlar, kategori, web sitesi ve tür (online platform / sabit fatura / değişken fatura) bulunur:
    - Online platformlar (kullanıcının istediği): Netflix, Spotify, YouTube (Premium), Amazon Prime, Hepsiburada (Premium), Trendyol. Uygulayıcının eklediği yaygın Türkiye platformları: Disney+, Exxen, TOD, Gain, Tabii.
    - Sabit faturalar: Türk Telekom, Turkcell, Vodafone, Superonline.
    - Değişken faturalar: Enerjisa, CK Enerji, İSKİ, ASKİ, İGDAŞ, Başkentgaz.
    Liste logo kataloğundan bağımsızdır. Logosu gömülü olmayan bir servis eşleşirse web sitesi alanı da dolar, logo izni açıksa mevcut logo indirici logoyu bulur. Eşleşme yoksa ad boş kalır.
  - **Kategori:** Marka eşleşirse formdaki mevcut kategori kuralı uygulanır. Kurum faturası eşleşirse kategori "Fatura" olur.
  - **Tutar ve para birimi:** Önce etiketli satırlara bakılır ("Ödenecek tutar", "Toplam", "Tutar", "Total", "Amount", "Fatura tutarı"). Bulunamazsa para birimi işaretli en büyük tutar alınır. `₺`/`TL`/`TRY` TRY olur, `$`/`USD` USD, `€`/`EUR` EUR. Türkçe (`1.234,56`) ve İngilizce (`1,234.56`) sayı biçimleri anlaşılır.
  - **Tarih:** Önce etiketli satırlara bakılır ("Son ödeme tarihi", "Yenileme tarihi", "Sonraki ödeme", "Next billing", "Renews on"). Bulunamazsa metindeki ilk geçerli tarih alınır. `gg.aa.yyyy`, `gg/aa/yyyy` ve Türkçe/İngilizce ay adlı tarihler ("17 Aralık 2026", "Dec 17, 2026") anlaşılır. Bulunan tarih başlangıç tarihi olur.
  - **Dönem:** Metinde "yıllık / annual / yearly" geçerse yıllık, "haftalık / weekly" geçerse haftalık olur. Hiçbiri yoksa aylık.
  - **Kurum faturası:** Eşleşen kurum bir elektrik, su veya doğalgaz kurumuysa "Tutar her ay değişiyor" anahtarı **kendiliğinden açılır** ve yalnızca ad, kategori ve tarih dolar. Kullanıcı isterse anahtarı kapatabilir; okunan tutar bu durumda tutar alanına yazılmış olarak bekler. (Uygulayıcının kararı: kullanıcı bu faturaları tutarsız eklemek istediğini söyledi.) İnternet ve telefon faturaları sabit sayılır ve anahtar kapalı kalır.
- Bulunan değerler forma yazılır, dolan alanlar kısa süre vurgulanır ve "Bilgileri kontrol et" mesajı gösterilir. **Otomatik kayıt yapılmaz.**
- Ne tutar ne tarih ne de ad bulunabildiyse "Faturada bilgi bulamadım" mesajı çıkar ve form değişmez. Yalnızca bulunan alanlar değişir, diğerlerine dokunulmaz.
- Okuma sırasında butonda yükleniyor göstergesi döner, buton tekrar basılamaz.
- Tanıyıcı ve resim seçici birer Riverpod provider arkasında olur. Testlerde sahte metinle değiştirilir (mevcut `imagePickerProvider` deseni gibi).

## Hedef dışı

- PDF okuma ve paylaş menüsünden ekleme (2. adım).
- Biyometrik kilit (3. adım) ve aylık özet bildirimi (4. adım).
- Ödeme geçmişi ve her ay gerçek tutarı girme.
- Değişken faturalar için ortalama tutar tahmini.
- Taranan fotoğrafı saklamak ya da abonelik görseli olarak kullanmak.
- SMS okuma.

## Anti-hedefler (çalışsa bile başarısızlık sayılır)

- Kullanıcının onayı olmadan kayıt oluşturmak.
- Faturanın internete gönderilmesi.
- Değişken bir faturanın herhangi bir yerde "0 ₺" olarak görünmesi ya da toplamları bozması.
- Taramanın, kullanıcının daha önce yazdığı bir alanı bulunamayan bir değerle silmesi.

## Kısıtlar

- Flutter, Riverpod, Drift, go_router. Mevcut yapı korunur (`features/<özellik>/{data,domain,presentation}`).
- ML Kit Android'de minSdk 21, iOS'ta 15.5+ ister. Android'de mevcut `flutter.minSdkVersion` kontrol edilir. Gerekirse iOS Podfile platformu yükseltilir.
- Kamera için Android'de ek izin gerekmez (image_picker sistem kamerasını kullanır). iOS `Info.plist`'e `NSCameraUsageDescription` eklenir.
- Görev dışı dosyalara biçimlendirme dahil dokunulmaz.

## Yaklaşımlar ("tutar yok" bilgisinin saklanması)

- **A) `isVariableAmount` işareti — seçilen.** Tek sütunluk basit bir güncelleme. Mevcut kayıtlar etkilenmez. Riski, bir yerde kontrolün unutulup "0 ₺" görünmesi. Bunu testler kapatır.
- **B) `amount` sütununu boş bırakılabilir yapmak.** Anlam olarak daha temiz ama SQLite'ta tablonun yeniden kurulmasını gerektiriyor ve tutarı kullanan dokuz dosyanın hepsinde tip değişiyor. Elendi.
- **C) Ayrı bir "fatura hatırlatıcısı" ekranı.** Takvim, bildirim ve kart mantığını ikinci kez yazmak ve aynı şeyi gösteren iki liste anlamına geliyor. Elendi.

OCR için bulut servisleri (Google Vision, LLM) internet, ücret ve gizlilik nedeniyle elendi. Cihazda çalışan ML Kit seçildi.

## Uygulayıcıya bırakılanlar

- Butonun ve vurgunun tam görseli (mevcut form tasarım diline uygun olmalı).
- Kurum faturası listesinin tam içeriği.
- Ayrıştırıcıdaki etiket ve kalıp listelerinin ayrıntıları (testlerle genişletilir).
- Uygulama sırası: önce Parça 1, sonra Parça 2.
