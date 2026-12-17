import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

/* Unit test for SubscriptionRepository BURADA UNIT TEST MANTIGI KURULDU RAM UZERINDE TEST EDERECEK COP BIRAKMIYOIR */

void main() {
  late AppDatabase db;
  late SubscriptionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SubscriptionRepository(db);
  });

  tearDown(() => db.close());

  Subscription sample({String name = 'Netflix'}) => Subscription(
    name: name,
    amount: 229.99,
    period: BillingPeriod.monthly,
    startDate: DateTime(2026, 1, 31),
  );

  test('ekleme sonrası liste güncellenir', () async {
    await repo.add(sample());

    final list = await repo.watchAll().first;

    expect(list, hasLength(1));
    expect(list.first.name, 'Netflix');
    expect(list.first.id, isNotNull);
    expect(list.first.period, BillingPeriod.monthly);
  });

  test('güncelleme alanı değiştirir', () async {
    final id = await repo.add(sample());
    await repo.update(sample(name: 'Spotify').copyWith(id: id));

    final list = await repo.watchAll().first;

    expect(list.single.name, 'Spotify');
  });

  test('silme kaydı kaldırır', () async {
    final id = await repo.add(sample());
    await repo.delete(id);

    final list = await repo.watchAll().first;

    expect(list, isEmpty);
  });

  test('ikon ve website kaydedilir, setIcon günceller ve temizler',
      () async {
    final id = await repo.add(sample().copyWith(
      iconPath: '/a.png',
      iconSource: IconSource.gallery,
      website: 'netflix.com',
    ));
    var s = (await repo.watchAll().first).single;
    expect(s.iconPath, '/a.png');
    expect(s.iconSource, IconSource.gallery);
    expect(s.website, 'netflix.com');

    await repo.setIcon(id, path: '/x.png', source: IconSource.downloaded);
    s = (await repo.watchAll().first).single;
    expect(s.iconPath, '/x.png');
    expect(s.iconSource, IconSource.downloaded);
    expect(s.website, 'netflix.com');

    await repo.setIcon(id, path: null, source: null);
    s = (await repo.watchAll().first).single;
    expect(s.iconPath, isNull);
    expect(s.iconSource, isNull);
    expect(s.website, 'netflix.com');
  });

  test('update ikon sütunlarına dokunmaz', () async {
    final id = await repo.add(sample());
    final formCopy = (await repo.watchAll().first).single;
    // Form açıkken arka plan senkronu logo yazar.
    await repo.setIcon(id, path: '/logo.png', source: IconSource.downloaded);

    await repo.update(formCopy.copyWith(name: 'Netflix HD'));

    final s = (await repo.watchAll().first).single;
    expect(s.name, 'Netflix HD');
    expect(s.iconPath, '/logo.png');
    expect(s.iconSource, IconSource.downloaded);
  });

  test('clearWebsite web sitesini siler', () async {
    await repo.add(sample().copyWith(website: 'netflix.com'));
    final s = (await repo.watchAll().first).single;

    await repo.update(s.copyWith(clearWebsite: true));

    expect((await repo.watchAll().first).single.website, isNull);
  });

  test('setIconIfEmpty yalnızca ikonu boş satırı yazar', () async {
    final id = await repo.add(sample());

    expect(
      await repo.setIconIfEmpty(id, path: '/a.png', source: IconSource.downloaded),
      isTrue,
    );
    expect(
      await repo.setIconIfEmpty(id, path: '/b.png', source: IconSource.downloaded),
      isFalse,
    );

    final s = (await repo.watchAll().first).single;
    expect(s.iconPath, '/a.png');
    expect(s.iconSource, IconSource.downloaded);
  });

  test('değişken tutar işareti kaydedilir ve okunur', () async {
    final id = await repo.add(
      sample(name: 'Elektrik').copyWith(amount: 0, isVariableAmount: true),
    );
    var s = (await repo.watchAll().first).single;
    expect(s.isVariableAmount, isTrue);
    expect(s.amount, 0);

    await repo.update(s.copyWith(id: id, isVariableAmount: false, amount: 50));
    s = (await repo.watchAll().first).single;
    expect(s.isVariableAmount, isFalse);
  });
}
