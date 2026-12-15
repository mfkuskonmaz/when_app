import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/logos/domain/avatar_source.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

Subscription s0(String name, {String? path, IconSource? src}) => Subscription(
  name: name,
  amount: 10,
  period: BillingPeriod.monthly,
  startDate: DateTime(2026, 1, 1),
  iconPath: path,
  iconSource: src,
);

void main() {
  test('galeri her şeyi yener', () {
    final r = resolveAvatar(
      s0('Netflix', path: '/g.png', src: IconSource.gallery),
      fileExists: (_) => true,
    );
    expect(r, isA<GalleryAvatar>());
  });

  test('marka indirilmişi yener', () {
    final r = resolveAvatar(
      s0('Netflix', path: '/d.png', src: IconSource.downloaded),
      fileExists: (_) => true,
    );
    expect(r, isA<BrandAvatar>());
  });

  test('eşleşme yoksa indirilmiş', () {
    final r = resolveAvatar(
      s0('Benim Servis', path: '/d.png', src: IconSource.downloaded),
      fileExists: (_) => true,
    );
    expect(r, isA<DownloadedAvatar>());
  });

  test('dosya silinmişse sonraki kaynağa düşer', () {
    expect(
      resolveAvatar(
        s0('Netflix', path: '/yok.png', src: IconSource.gallery),
        fileExists: (_) => false,
      ),
      isA<BrandAvatar>(),
    );
    expect(
      resolveAvatar(
        s0('Benim', path: '/yok.png', src: IconSource.downloaded),
        fileExists: (_) => false,
      ),
      isA<InitialAvatar>(),
    );
  });

  test('baş harf büyük ve rengi aynı adda sabit', () {
    final a = resolveAvatar(s0('kira')) as InitialAvatar;
    final b = resolveAvatar(s0('kira')) as InitialAvatar;
    expect(a.letter, 'K');
    expect(a.color, b.color);
  });

  test('boş ad çökmez, ? harfi verir', () {
    final a = resolveAvatar(s0('   ')) as InitialAvatar;
    expect(a.letter, '?');
  });
}
