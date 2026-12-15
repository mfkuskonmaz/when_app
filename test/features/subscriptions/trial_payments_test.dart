import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/notifications/domain/reminder_schedule.dart';
import 'package:when_app/features/stats/domain/spending_stats.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/payment_schedule.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

void main() {
  final start = DateTime(2026, 1, 10);
  final trialEnd = DateTime(2026, 2, 5);

  test('nextPaymentDate deneme bitmeden ödeme günü vermez', () {
    final next = nextPaymentDate(
      start,
      BillingPeriod.monthly,
      from: DateTime(2026, 1, 20),
      trialEnd: trialEnd,
    );
    expect(next, DateTime(2026, 2, 10));
  });

  test('occursOn deneme süresindeki günlerde false döner', () {
    expect(
      occursOn(start, BillingPeriod.monthly, DateTime(2026, 1, 10),
          trialEnd: trialEnd),
      isFalse,
    );
    expect(
      occursOn(start, BillingPeriod.monthly, DateTime(2026, 2, 10),
          trialEnd: trialEnd),
      isTrue,
    );
  });

  test('upcomingReminders deneme süresindeki ödemeleri atlar', () {
    final reminders = upcomingReminders(
      startDate: start,
      period: BillingPeriod.monthly,
      now: DateTime(2026, 1, 1),
      trialEnd: trialEnd,
      count: 1,
    );
    expect(reminders.single.paymentDate, DateTime(2026, 2, 10));
  });

  test('summarize denemedeki abonelikleri toplama katmaz', () {
    final subs = [
      Subscription(
        name: 'A',
        amount: 100,
        period: BillingPeriod.monthly,
        startDate: start,
        trialEndDate: trialEnd,
      ),
      Subscription(
        name: 'B',
        amount: 50,
        period: BillingPeriod.monthly,
        startDate: start,
      ),
    ];
    final during = summarize(subs, 'TRY', now: DateTime(2026, 1, 20));
    expect(during.monthlyTotal, 50);
    final after = summarize(subs, 'TRY', now: DateTime(2026, 2, 6));
    expect(after.monthlyTotal, 150);
  });
}
