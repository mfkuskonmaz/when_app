import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/domain/trial.dart';

Subscription sub({DateTime? trialEndDate}) {
  return Subscription(
    name: 'Netflix',
    amount: 199,
    period: BillingPeriod.monthly,
    startDate: DateTime(2026, 1, 1),
    trialEndDate: trialEndDate,
  );
}

void main() {
  group('trialDaysLeft', () {
    final now = DateTime(2026, 12, 10, 15, 30);

    test('deneme yoksa null', () {
      expect(trialDaysLeft(sub(), now), isNull);
    });

    test('bitişe 3 gün varsa 3', () {
      final s = sub(trialEndDate: DateTime(2026, 12, 13));
      expect(trialDaysLeft(s, now), 3);
    });

    test('bugün bitiyorsa 0 (saat fark etmez)', () {
      final s = sub(trialEndDate: DateTime(2026, 12, 10));
      expect(trialDaysLeft(s, now), 0);
    });

    test('bitmişse null', () {
      final s = sub(trialEndDate: DateTime(2026, 12, 9));
      expect(trialDaysLeft(s, now), isNull);
    });

    group('trialLabel', () {
      test('bugün, yarın ve gün sayısı yazıları', () {
        expect(trialLabel(0), 'Deneme bugün bitiyor');
        expect(trialLabel(1), 'Deneme yarın bitiyor');
        expect(trialLabel(5), 'Deneme 5 gün sonra bitiyor');
      });
    });
  });

  group('copyWith', () {
    test('deneme tarihini korur', () {
      final s = sub(trialEndDate: DateTime(2026, 12, 20));
      expect(s.copyWith(name: 'Başka').trialEndDate, DateTime(2026, 12, 20));
    });

    test('clearTrialEndDate ile temizler', () {
      final s = sub(trialEndDate: DateTime(2026, 12, 20));
      expect(s.copyWith(clearTrialEndDate: true).trialEndDate, isNull);
    });
  });

  group('repository', () {
    late AppDatabase db;
    late SubscriptionRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = SubscriptionRepository(db);
    });

    tearDown(() => db.close());

    test('deneme tarihi kaydedilir ve okunur', () async {
      await repo.add(sub(trialEndDate: DateTime(2026, 12, 20)));
      final list = await repo.watchAll().first;
      expect(list.single.trialEndDate, DateTime(2026, 12, 20));
    });

    test('deneme tarihi olmayan abonelikte null döner', () async {
      await repo.add(sub());
      final list = await repo.watchAll().first;
      expect(list.single.trialEndDate, isNull);
    });

    test('güncellemede deneme tarihi temizlenebilir', () async {
      final id = await repo.add(sub(trialEndDate: DateTime(2026, 12, 20)));
      final saved = (await repo.watchAll().first).single;
      expect(saved.id, id);

      await repo.update(saved.copyWith(clearTrialEndDate: true));
      final after = (await repo.watchAll().first).single;
      expect(after.trialEndDate, isNull);
    });
  });
}