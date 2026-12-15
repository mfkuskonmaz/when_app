# WhenApp — Modern Arayüz Tasarımı

Tarih: 2026-12-16
Durum: Taslak, kullanıcının belgeyi onaylaması bekleniyor (yaklaşım ve aşama sırası onaylandı)

## Amaç ve neden

WhenApp (Flutter, abonelik ve tekrarlayan ödeme takvimi) işlevsel olarak çalışıyor ama görünümü sade: tek tonlu lacivert tema, düz `ListTile` satırları, baş harfli avatarlar, neredeyse hiç animasyon yok. Gezinme ekranın en üstündeki küçük ikonlarla yapılıyor ve başparmakla ulaşmak zor.

Hedef, uygulamayı modern ve kullanıcı dostu bir arayüze taşımak. İşlevler değişmiyor, görünüm ve kullanım akışı değişiyor.

Kullanıcının dile getirdiği dört sorun:
1. Üstteki kısım fazla yukarıda kalıyor, debug düğmesine basılamıyor.
2. Renkler fazla basit.
3. Animasyonlar yetersiz.
4. Aboneliklerde sadece baş harf değil, görsel (logo veya fotoğraf) olsun.

## Hedefler

- **Alt menü:** Ana sayfa · Takvim · Özet · Ayarlar sekmeleri. Üst çubukta sadece selamlama ve başlık kalır.
- **Renk yönü "A":** lacivert kimlik (`#1E1B4B`) korunur. Toplam kartı ve "+" düğmesi lacivert → indigo (`#4F46E5`) → mor (`#8B5CF6`) geçişli. Zemin açık ve ferah (`#F6F5FB` civarı). Abonelikler gölgeli, yuvarlak köşeli ayrı kartlarda.
- **Aciliyet renkli kalan gün etiketi:** yakın ödemeler kırmızımsı (örneğin 0–3 gün), uzaktakiler mor/indigo tonda.
- **Abonelik görselleri:** gömülü popüler marka logoları, izinle internetten logo ve galeriden fotoğraf. Hiçbiri yoksa baş harf, yeni renklerle.
- **Sekiz animasyonun hepsi** (aşağıdaki listeye bakın).
- **Diğer ekranlar:** form, takvim, özet ve ayarlar aynı görsel dile uyarlanır.
- **Koyu tema:** A yönünün uyumlu bir koyu karşılığı hazırlanır. Sistem ayarına göre açık veya koyu tema seçimi bugünkü gibi kalır.

## Hedef dışı

- Yeni işlev eklenmesi yok. Hesaplama, bildirim, deneme süresi gibi mantıkların hepsi aynen kalıyor.
- Türkçe dışındaki diller yok.
- Tema seçici (kullanıcının açık/koyu temayı elle seçmesi) yok.
- iOS'a özel ince ayar yok. Hedef Android, ama kod platformdan bağımsız kalmalı.

## Anti-hedefler (çalışsa bile başarısızlık sayılır)

- Animasyonların uygulamayı yavaş veya ağır hissettirmesi. Animasyonlar kısa olmalı (yaklaşık 200–450 ms) ve akışı engellememeli.
- Kullanıcıdan izin almadan internete veri gönderilmesi.
- Herhangi bir aşamanın sonunda uygulamanın çalışmaz halde kalması.
- Mevcut verilerin kaybolması. Veritabanı geçişi mevcut abonelikleri korumalı.

## Kısıtlar

- Flutter, Riverpod, go_router, drift ve `material_ui` paketi kullanılıyor. Mevcut yapı korunacak: `lib/features/<özellik>/{data,domain,presentation}`.
- Veritabanı şeması şu an sürüm 2. Görsel alanı için sürüm 3'e çıkılacak ve `onUpgrade` içinde sütun eklenecek.
- Uygulamanın internet izni yok. Logo indirmek için `android/app/src/main/AndroidManifest.xml` dosyasına `INTERNET` izni eklenmeli (debug derlemesinde vardır, release'de yoktur).
- Mevcut testler (`test/` altındakiler, `calendar_page_test` dahil) geçmeye devam etmeli. Arayüz değiştikçe widget testleri güncellenebilir, ama mantık testlerinin değişmesi gerekmemeli.
- Commit mesajları Türkçe yapıda yazılacak, teknik terimler İngilizce kalacak, `Co-Authored-By` satırı eklenmeyecek.

## Yaklaşımlar

1. **Kendi tasarım sistemimiz ve Flutter'ın yerleşik araçları (seçildi).** Renk, gradyan ve aciliyet renkleri tek bir tema dosyasında ve bir `ThemeExtension` içinde toplanır. Alt menü, go_router'ın `StatefulShellRoute.indexedStack` yapısıyla kurulur, böylece her sekme kendi kaydırma konumunu korur. Animasyonlar Flutter'ın yerleşik araçlarıyla yapılır (implicit animasyonlar, `Hero`, `AnimatedList`/kendi stagger'ımız, `TweenAnimationBuilder`). "+" düğmesinin forma dönüşmesi için Google'ın `animations` paketindeki `OpenContainer` kullanılır.
   Eklenecek paketler: `animations`, `flutter_svg`, `image_picker`, `http`.
   Artısı az bağımlılık ve kolay bakım. Eksisi biraz daha fazla elle yazılan animasyon kodu.
2. **`flutter_animate` ağırlıklı.** Efektler daha az kodla yazılır, ama her ekran bir dış kütüphaneye bağımlı hale gelir ve kazanç birkaç animasyonla sınırlı kalır. Seçilmedi.

Kullanıcı 1'i onayladı.

## Kullanıcının verdiği kararlar

### 1. Gezinme
- Alt menüde dört sekme var: Ana sayfa (`/`), Takvim, Özet, Ayarlar. Material 3 `NavigationBar` kullanılır, seçili sekmede hap şeklinde vurgu olur.
- Form (`/form`) alt menünün dışında, tam ekran açılır.
- Debug test bildirimi düğmesi ana sayfadaki üst çubuktan kaldırılıp Ayarlar'a taşınır. Büyük bir dokunma alanı olur ve yine sadece `kDebugMode` iken görünür.

### 2. Ana sayfa (taslak "A")

```
┌────────────────────────────┐
│ Merhaba 👋                 │
│ ┌────────────────────────┐ │
│ │ Aylık toplam  (gradyan)│ │
│ │ ₺1.284,90              │ │
│ │ 7 aktif · Sıradaki: 2g │ │
│ └────────────────────────┘ │
│ [🔍 Abonelik ara        ]  │
│ (Tümü)(Eğlence)(Müzik)…    │
│ ┌──┐ Netflix     ₺229,99   │
│ │N │ 18 Ara·Aylık [2 gün]  │ ← kart, gölge
│ └──┘                       │
│ ┌──┐ Spotify      ₺99,00   │
│ └──┘ 22 Ara·Aylık [6 gün]  │
│                       (+)  │
├────────────────────────────┤
│ 🏠 Ana  📅 Takvim 📊 Özet ⚙│
└────────────────────────────┘
```

- Toplam kartında aylık toplam (her para birimi ayrı satırda, bugünkü kural), aktif abonelik sayısı ve sıradaki ödemeye kalan gün yazar.
- Arama ve kategori çipleri bugünkü gibi çalışır, yeni stile uyarlanır.
- Satırlar ayrı kartlar halinde, aralarındaki `Divider` kalkar.
- Duraklatılanlar bölümü kalır, soluk görünüm devam eder.
- Deneme süresi etiketi kalır (üçüncül renkte).

### 3. Abonelik görselleri

Görsel şu öncelik sırasıyla seçilir:
1. **Kullanıcının galeriden seçtiği fotoğraf.** Formdaki görselin üstüne dokunulunca "Galeriden seç / Logoyu kullan / Kaldır" seçenekleri çıkar. Fotoğraf uygulamanın belgeler klasörüne kopyalanır, yolu veritabanında saklanır.
2. **Gömülü logo.** Abonelik adı, gömülü listedeki bir markayla eşleşirse o logo gösterilir. Eşleşme büyük/küçük harf ve Türkçe karakterlerden bağımsız yapılır, birkaç takma ad desteklenir (örneğin "YouTube Premium" → youtube, "Disney+" → disneyplus).
3. **İnternetten indirilmiş logo.** Yalnızca kullanıcı izin verdiyse.
4. **Baş harf.** Yeni renklerle, isimden türetilen sabit bir renkte yuvarlak kare.

**Gömülü logolar (kullanıcı kararı: 50–60 servis):** Simple Icons setinden (CC0 lisanslı SVG) seçilen 50–60 popüler servis kullanılır: Türkiye'de ve dünyada yaygın yayın, müzik, depolama, yazılım, oyun ve haber servisleri. Logolar tek renkli SVG olarak `assets/logos/` altına konur ve markanın kendi renginde bir kutunun içinde beyaz olarak çizilir. Liste, slug, görünen ad, takma adlar ve hex rengi içeren tek bir Dart dosyasında tutulur. Marka logolarının mağaza yayınında telif riski taşıdığı kullanıcıya söylendi, kullanıcı gömülü logo yolunu seçti.

**İnternetten logo (izinli):**
- *Benim kararım:* Soru, kayıt anında değil formda sorulur: girilen ad gömülü listeyle eşleşmiyorsa ve kullanıcı daha önce karar vermemişse, ad alanından çıkıldığında (veya en geç "Kaydet"e basıldığında, kayıttan önce) bir kez sorulur: "Listede olmayan servislerin logosunu internetten bulayım mı?" (Evet / Hayır). Cevap `shared_preferences` ile saklanır.
- Ayarlar'da "İnternetten logo bul" anahtarı bulunur, bu tercih oradan değiştirilebilir. *Benim kararım:* Anahtar kapatılınca yeni indirme yapılmaz, daha önce indirilmiş logolar görünmeye devam eder.
- İzin verilmişse ve gömülü eşleşme yoksa formda isteğe bağlı bir "Web sitesi" alanı görünür. Bu alan isimden tahmin edilen alan adıyla önceden doldurulur (boşluklar ve özel karakterler atılıp `.com` eklenir), kullanıcı düzeltebilir.
- *Benim kararım:* İndirme, kaydı ve onay animasyonunu bekletmez. Kayıt hemen yapılır, logo arka planda bir servis tarafından indirilir. Logo bir favicon/logo servisinden alınır, belgeler klasörüne kaydedilir ve yolu veritabanına yazılır, böylece liste kendiliğinden güncellenir. Her abonelik için sadece bir kez indirilir. Web sitesi değişirse yeniden indirilir.
- Hata olursa veya logo bulunamazsa sessizce baş harfe düşülür, kullanıcıya hata gösterilmez.
- **Mevcut abonelikler (kullanıcı kararı):** İzin verildiği anda (ilk "Evet" veya Ayarlar'daki anahtarın açılması), gömülü eşleşmesi ve görseli olmayan bütün mevcut abonelikler için logolar arka planda toplu olarak indirilir. Uygulama açılışında, izin açıksa ve eksik logo kaldıysa (daha önce başarısız olanlar dahil) bir kez daha denenir. *Benim kararım:* İndirmeler sırayla yapılır, aynı anda ağır yük bindirilmez. Başarısız olan bir abonelik bir sonraki açılışa kadar tekrar denenmez.

**Veri modeli:** `Subscription` ve `Subscriptions` tablosuna üç nullable alan eklenir:
- `iconPath`: yerel dosya yolu
- `iconSource`: `gallery` veya `downloaded`. *Benim kararım:* Bu alan, öncelik sırasının uygulanabilmesi için var.
- `website`: kullanıcının girdiği ya da tahmin edilen alan adı

Öncelik kuralları:
- Galeri fotoğrafı her zaman kazanır.
- `downloaded` bir logo varken ad gömülü bir markayla eşleşirse gömülü logo gösterilir.
- Formdaki "Logoyu kullan" seçeneği galeri fotoğrafını kaldırır ve dosyasını siler.

Şema sürüm 3'e çıkar. Abonelik silinirken varsa yerel görsel dosyası da silinir.

### 4. Renkler ve tema
- Ana renk `#1E1B4B`, vurgu renkleri indigo `#4F46E5` ve mor `#8B5CF6`.
- `ThemeExtension` (örneğin `AppColors`) şunları taşır:
  - Ana gradyan
  - Aciliyet renkleri: yakın (kırmızı/gül tonu), orta (isteğe bağlı turuncu), uzak (indigo), her biri için zemin ve yazı rengi
  - Kart gölgesi
- Koyu tema: koyu lacivert zemin, gradyan aynı kalır, kartlar hafif açık yüzeyli olur.
- Köşe yuvarlaklıkları: kartlar 16–22, düğmeler 14–17.

### 5. Animasyonlar (sekizi de)
1. **Liste sırayla belirir:** ana sayfa ilk açıldığında kartlar alttan kayarak ve belirerek, her biri yaklaşık 40–60 ms gecikmeyle gelir. Her yeniden çizimde değil, yalnızca ilk açılışta oynar.
2. **Toplam sayarak artar:** aylık toplam açılışta 0'dan, değiştiğinde de eski değerden yeni değere doğru sayaç gibi akar.
3. **Logo detaya uçar:** listedeki logo ile formun başındaki büyük logo bir `Hero` ile bağlanır.
4. **Alt menü yaylanır:** seçili sekme vurgusu yay eğrisiyle kayar, ikon hafifçe büyür.
5. **Dokununca çöker:** kartlar basılı tutulurken yaklaşık 0.96 ölçeğe iner, bırakınca geri döner.
6. **Kaydırarak silme canlanır:** kaydırma ilerledikçe çöp kutusu ikonu büyür, kart akıcı şekilde çıkar. Onay iletişim kutusu kalır.
7. **"+" düğmesi forma dönüşür:** `OpenContainer` ile düğme genişleyip "Yeni abonelik" ekranına dönüşür.
8. **Kaydedince onay işareti:** kayıt sonrası kısa (yaklaşık 700 ms) bir tik animasyonu gösterilir, ardından listeye dönülür.

Sistemde "animasyonları kaldır" erişilebilirlik ayarı açıksa (`MediaQuery.disableAnimations`) animasyonlar kısaltılır veya atlanır.

## Aşamalar (sırası kullanıcı onaylı)

Her aşamanın sonunda uygulama çalışır halde olmalı, testler geçmeli ve aşama ayrı commit(ler) halinde kaydedilmeli.

1. **Tema ve alt menü:** `AppTheme` ve `AppColors` yazılır, `StatefulShellRoute` ile alt menü kurulur, sayfalardaki üst çubuk ikonları kaldırılır, debug düğmesi Ayarlar'a taşınır.
2. **Ana sayfa kartları:** gradyan toplam kartı, kart satırları ve aciliyet etiketleri.
3. **Logolar ve fotoğraflar:** veritabanı geçişi, gömülü logo seti ve eşleştirme, galeri seçimi, izin akışı ve internetten indirme, Ayarlar'daki anahtar.
4. **Animasyonlar:** sekiz animasyon.
5. **Diğer ekranlar:** form, takvim, özet ve ayarların yeni dile uyarlanması (takvimde ve özette de logolar).

## Kurucuya bırakılanlar

- Tam renk değerleri, ölçüler ve animasyon süreleri (yukarıdaki aralıklar içinde).
- Gömülü logo listesinin tam içeriği (50–60 popüler servis, Türkiye'de yaygın olanlar dahil: Netflix, Spotify, YouTube, Disney+, Amazon Prime, Exxen, BluTV, Gain, iCloud, Google One, ChatGPT gibi). Simple Icons'ta bulunmayan servisler listeye alınmaz.
- Hangi favicon/logo servisinin kullanılacağı ve görsel çözünürlüğü.
- Aciliyet eşikleri (yakın için 0–3 gün önerisi).
- Dosya ve widget isimlendirmesi, yeniden kullanılabilir widget'ların `lib/core/widgets/` gibi bir yere konması.
- Takvim ve özet ekranlarının ayrıntılı yerleşimi (A diline uygun olması şartıyla).
