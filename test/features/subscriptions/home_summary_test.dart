import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/home_summary.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

Subscription sub({
  String name = 'X',
  double amount = 10,
  String currency = 'TRY',
  DateTime? start,
  bool active = true,
}) =>
    Subscription(
      name: name,
      amount: amount,
      currency: currency,
      period: BillingPeriod.monthly,
      startDate: start ?? DateTime(2026, 1, 20),
      isActive: active,
    );

void main() {
  test('aktif sayısı ve sıradaki gün', () {
    final now = DateTime(2026, 12, 16);
    final s = buildHomeSummary([
      sub(name: 'A', start: DateTime(2026, 1, 18)),
      sub(name: 'B', start: DateTime(2026, 1, 25)),
      sub(name: 'C', start: DateTime(2026, 1, 17), active: false),
    ], now);
    expect(s.activeCount, 2);
    expect(s.nextInDays, 2);
  });

  test('aktif yoksa nextInDays null', () {
    expect(buildHomeSummary([], DateTime(2026, 12, 16)).nextInDays, isNull);
  });

  test('para birimleri ayrı toplanır', () {
    final s = buildHomeSummary([
      sub(amount: 100, currency: 'TRY'),
      sub(amount: 10, currency: 'USD'),
    ], DateTime(2026, 12, 16));
    expect(s.monthlyTotals.keys.toSet(), {'TRY', 'USD'});
  });

  test('sıradaki gün verilen tarihe göre hesaplanır, cihaz saatine göre değil', () {
    final now = DateTime(2025, 6, 16);
    final s = buildHomeSummary([sub(start: DateTime(2025, 1, 18))], now);
    expect(s.nextInDays, 2);
  });

  test('denemedeki abonelikler sayılır', () {
    final now = DateTime(2026, 3, 1);
    final s = buildHomeSummary([
      sub(name: 'A'),
      Subscription(
        name: 'B',
        amount: 10,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 2, 20),
        trialEndDate: DateTime(2026, 3, 20),
      ),
    ], now);
    expect(s.trialCount, 1);
  });

  test('yalnızca değişken kaydı olan para birimi toplamlarda görünmez', () {
    final now = DateTime(2026, 12, 16);
    final s = buildHomeSummary([
      sub(name: 'Netflix', amount: 100, currency: 'TRY', start: DateTime(2026, 1, 25)),
      Subscription(
        name: 'Elektrik',
        amount: 0,
        currency: 'USD',
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 18),
        isVariableAmount: true,
      ),
    ], now);

    expect(s.monthlyTotals.keys.toList(), ['TRY']);
    expect(s.monthlyTotals['TRY'], 100);
    expect(s.activeCount, 2);
    expect(s.nextInDays, 2);
  });
}
