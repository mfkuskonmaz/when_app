import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/notifications/domain/trial_reminder.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

void main() {
  group('upcomingTrialReminders', () {
    final trialEnd = DateTime(2026, 12, 20);

    test('7, 3 ve 1 gün önce saat 09:00 için hatırlatma üretir', () {
      final result = upcomingTrialReminders(
        trialEnd: trialEnd,
        now: DateTime(2026, 12, 10, 12),
      );

      expect(result.map((r) => r.remindAt), [
        DateTime(2026, 12, 13, 9),
        DateTime(2026, 12, 17, 9),
        DateTime(2026, 12, 19, 9),
      ]);
      expect(result.map((r) => r.daysLeft), [7, 3, 1]);
    });

    test('geçmişte kalan hatırlatmaları atlar', () {
      final result = upcomingTrialReminders(
        trialEnd: trialEnd,
        now: DateTime(2026, 12, 15, 12),
      );

      expect(result.map((r) => r.daysLeft), [3, 1]);
    });

    test('hepsi geçmişteyse boş liste döner', () {
      final result = upcomingTrialReminders(
        trialEnd: trialEnd,
        now: DateTime(2026, 12, 19, 10),
      );

      expect(result, isEmpty);
    });

    test('yıl sınırını doğru geçer', () {
      final result = upcomingTrialReminders(
        trialEnd: DateTime(2027, 1, 3),
        now: DateTime(2026, 12, 1),
      );

      expect(result.first.remindAt, DateTime(2026, 12, 27, 9));
    });
  });

  group('trialReminderTitle', () {
    test('1 gün kala "yarın" der', () {
      expect(trialReminderTitle(1, 'Netflix'), 'Deneme yarın bitiyor: Netflix');
    });

    test('3 gün kala gün sayısını yazar', () {
      expect(
        trialReminderTitle(3, 'Netflix'),
        'Deneme 3 gün sonra bitiyor: Netflix',
      );
    });
  });

  group('trialReminderBody', () {
    test('değişken kayıtta tutar yer almaz', () {
      final variable = Subscription(
        name: 'Elektrik',
        amount: 0,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        isVariableAmount: true,
      );
      expect(
        trialReminderBody(variable),
        'İptal etmezsen ödemeye başlayacaksın.',
      );
    });

    test('sabit kayıtta tutar yer alır', () {
      final fixed = Subscription(
        name: 'Netflix',
        amount: 229.99,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
      );
      expect(
        trialReminderBody(fixed),
        'İptal etmezsen ${formatMoney(229.99, 'TRY')} ödemeye başlayacaksın.',
      );
    });
  });
}
