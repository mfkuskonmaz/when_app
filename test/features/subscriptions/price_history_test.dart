import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/price_change.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

PriceChange _change(
  double from,
  double to, {
  int sub = 1,
  DateTime? at,
}) =>
    PriceChange(
      subscriptionId: sub,
      oldAmount: from,
      newAmount: to,
      currency: 'TRY',
      changedAt: at ?? DateTime(2026, 6, 1),
    );

void main() {
  group('PriceChange alan mantığı', () {
    test('yüzde ve yön hesaplanır', () {
      final up = _change(100, 140);
      expect(up.isIncrease, isTrue);
      expect(up.percent, closeTo(40, 0.001));

      final down = _change(200, 150);
      expect(down.isIncrease, isFalse);
      expect(down.percent, closeTo(-25, 0.001));
    });

    test('zincirde toplam değişim ilk eski fiyattan son yeni fiyata hesaplanır', () {
      final chain = [
        _change(100, 120, at: DateTime(2026, 2, 1)),
        _change(120, 150, at: DateTime(2026, 8, 1)),
      ];
      expect(totalChangePercent(chain), closeTo(50, 0.001));
    });

    test('since öncesindeki değişiklikler toplama dahil edilmez', () {
      final chain = [
        _change(100, 120, at: DateTime(2024, 2, 1)),
        _change(120, 150, at: DateTime(2026, 8, 1)),
      ];
      expect(
        totalChangePercent(chain, since: DateTime(2026, 1, 1)),
        closeTo(25, 0.001),
      );
      expect(totalChangePercent(chain, since: DateTime(2027, 1, 1)), isNull);
      expect(totalChangePercent(const []), isNull);
    });

    test('percentChangeLabel zam, indirim ve çok küçük değişimi yazar', () {
      expect(percentChangeLabel(14.6), '↑ %15');
      expect(percentChangeLabel(-8), '↓ %8');
      expect(percentChangeLabel(0.2), '↑ <%1');
    });
  });

  group('SubscriptionRepository fiyat geçmişi', () {
    late AppDatabase db;
    late SubscriptionRepository repo;
    final now = DateTime(2026, 12, 1, 10);

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = SubscriptionRepository(db, clock: () => now);
    });

    tearDown(() => db.close());

    Subscription sample({double amount = 100, String currency = 'TRY'}) =>
        Subscription(
          name: 'Spotify',
          amount: amount,
          currency: currency,
          period: BillingPeriod.monthly,
          startDate: DateTime(2026, 1, 1),
        );

    Future<Subscription> addAndGet(Subscription s) async {
      await repo.add(s);
      return (await repo.watchAll().first).single;
    }

    test('tutar değişince eski ve yeni fiyat tarihiyle kaydedilir', () async {
      final saved = await addAndGet(sample());
      await repo.update(saved.copyWith(amount: 140));

      final changes = await repo.watchPriceChanges().first;
      expect(changes, hasLength(1));
      expect(changes.single.subscriptionId, saved.id);
      expect(changes.single.oldAmount, 100);
      expect(changes.single.newAmount, 140);
      expect(changes.single.currency, 'TRY');
      expect(changes.single.changedAt, now);
    });

    test('tutar aynı kalırsa kayıt eklenmez', () async {
      final saved = await addAndGet(sample());
      await repo.update(saved.copyWith(name: 'Spotify Premium'));

      expect(await repo.watchPriceChanges().first, isEmpty);
    });

    test('para birimi değişirse zam sayılmaz', () async {
      final saved = await addAndGet(sample());
      await repo.update(saved.copyWith(amount: 10, currency: 'USD'));

      expect(await repo.watchPriceChanges().first, isEmpty);
    });

    test('değişken tutarlı kayda geçiş ya da geri dönüş zam sayılmaz', () async {
      final saved = await addAndGet(sample());
      await repo.update(saved.copyWith(amount: 0, isVariableAmount: true));
      final variable = (await repo.watchAll().first).single;
      await repo.update(variable.copyWith(amount: 90, isVariableAmount: false));

      expect(await repo.watchPriceChanges().first, isEmpty);
    });

    test('ardışık değişiklikler eskiden yeniye sıralanır', () async {
      final saved = await addAndGet(sample());
      await repo.update(saved.copyWith(amount: 120));
      await repo.update(saved.copyWith(amount: 150));

      final changes = await repo.watchPriceChanges().first;
      expect(changes.map((c) => c.newAmount), [120, 150]);
      expect(changes.map((c) => c.oldAmount), [100, 120]);
    });

    test('abonelik silinince fiyat geçmişi de silinir', () async {
      final saved = await addAndGet(sample());
      await repo.update(saved.copyWith(amount: 140));
      await repo.delete(saved.id!);

      expect(await repo.watchPriceChanges().first, isEmpty);
      expect(await repo.watchAll().first, isEmpty);
    });
  });
}
