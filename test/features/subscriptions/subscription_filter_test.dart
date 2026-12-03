import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/domain/subscription_filter.dart';

Subscription sub(String name, {String category = 'Diğer'}) {
  return Subscription(name: name,
      amount: 100,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 1, 1),
      category: category,
  );
}

void main() {
  final spotify = sub('Spotify', category: 'Müzik');
  final netflix = sub('Netflix', category: 'Eğlence');
  final internet = sub('İnternet', category: 'Fatura');
  final yillik = sub('Yıllık Üyelik', category: 'Spor');
  final all = [spotify, netflix, internet, yillik];

  test('arama ve kategori boşsa hepsi döner', () {
    expect(filterSubscriptions(all), all);
  });

  test('büyük küçük harf fark etmez', () {
    expect(filterSubscriptions(all, query: 'SPOTIFY'), [spotify]);
  });

  test('Türkçe karakterler İngilizce karşılığıyla eşleşir', () {
    expect(filterSubscriptions(all, query: 'internet'), [internet]);
    expect(filterSubscriptions(all, query: 'yillik'), [yillik]);
    expect(filterSubscriptions(all, query: 'ÜYELİK'), [yillik]);
  });

  test('kelimenin bir kısmı da bulunur', () {
    expect(filterSubscriptions(all, query: 'flix'), [netflix]);
  });

  test('kategoriye göre süzer', () {
    expect(filterSubscriptions(all, category: 'Müzik'), [spotify]);
  });

  test('arama ve kategori birlikte çalışır', () {
    expect(
      filterSubscriptions(all, query: 'net', category: 'Eğlence'),
      [netflix],
    );
    expect(
      filterSubscriptions(all, query: 'net', category: 'Müzik'),
      isEmpty,
    );
  });

  test('eşleşme yoksa boş liste döner', () {
    expect(filterSubscriptions(all, query: 'xyz'), isEmpty);
  });

  test('categoriesOf tekrarsız ve sıralı döner', () {
    final list = [spotify, sub('Tidal', category: 'Müzik'), netflix];
    expect(categoriesOf(list), ['Eğlence', 'Müzik']);
  });
}  /*
Subscription sub(...): Test boyunca tekrar tekrar abonelik oluşturmamak için küçük bir yardımcı fonksiyon.
Tutar, dönem ve tarih bizi ilgilendirmediği için sabit verdik, sadece ad ve kategori değişiyor.

final all = [...]: Dört farklı aboneliği bir kez tanımlayıp her testte kullanıyoruz.

expect(filterSubscriptions(all, query: 'SPOTIFY'), [spotify]): "Büyük harfle arasam da Spotify bulunmalı" demek. Beklenen sonuç, listede tek eleman.

Türkçe test: Üç ayrı yazım denemesi (internet → İnternet, yillik → Yıllık, ÜYELİK → Üyelik). Türkçe harf farkı en kolay bozulan yer olduğu için ayrı test ettik.

Kategori + arama testi: Aynı arama (net) iki kategoride denenir. Biri sonuç verir, diğeri isEmpty döner, yani iki filtre gerçekten birlikte (ve mantığı) çalışıyor.

categoriesOf testi: Aynı kategoriden iki abonelik verdik (Müzik), sonuçta tek görünmeli ve sıralı olmalı.
*/
