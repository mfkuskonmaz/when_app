import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/stats/domain/spending_stats.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

Subscription sub({
  required double amount,
BillingPeriod period = BillingPeriod.monthly,
String currency = 'TRY',
String category = 'Diğer',
bool isActive = true,
})
{
  return Subscription(
    name: 'Test',
    amount: amount,
    currency: currency, // bu olmadigi icin hata almistim USD ile TRY parametrelerini alirken hata aliyordu
    period: period,
    startDate: DateTime(2026,1,1),
    category: category,
    isActive: isActive,
  );
}
void main(){
  group('monthlyCost', () {
    test('aylık olduğu gibi kalır', () {
      expect(monthlyCost(sub(amount: 199)), 199);
    });

    test('yıllık 12\'ye bölünür', () {
      expect(
        monthlyCost(sub(amount: 1200, period: BillingPeriod.yearly)),
        100,
      );
    });
    test('haftalık 52/12 ile çarpılır', () {
      expect(
        monthlyCost(sub(amount: 100, period: BillingPeriod.weekly)),
        closeTo(433.33, 0.01),
      );
    });
  });

  group('yearlyCost', () {
    test('aylık 12 ile çarpılır', () {
      expect(yearlyCost(sub(amount: 100)), 1200);
    });

    test('haftalık 52 ile çarpılır', () {
      expect(yearlyCost(sub(amount: 10, period: BillingPeriod.weekly)), 520);
    });

    test('yıllık olduğu gibi kalır', () {
      expect(
        yearlyCost(sub(amount: 999, period: BillingPeriod.yearly)),
        999,
      );
    });
  });

  group('summarize', () {
    test('pasif ve farklı para birimindeki abonelikleri dışarıda bırakır', () {
      final result = summarize([
        sub(amount: 100),
        sub(amount: 50, isActive: false),
        sub(amount: 20, currency: 'USD'),
      ], 'TRY');

      expect(result.count, 1);
      expect(result.monthlyTotal, 100);
      expect(result.yearlyTotal, 1200);
    });



    test('kategorilere göre toplar', () {
      final result = summarize([
        sub(amount: 100, category: 'Müzik'),
        sub(amount: 50, category: 'Müzik'),
        sub(amount: 30, category: 'Eğlence'),
      ], 'TRY');

      expect(result.byCategory['Müzik'], 150);
      expect(result.byCategory['Eğlence'], 30);
    });
  });

  test('denemedeki abonelikler toplama girmez ama ayrıca sayılır', () {
    final now = DateTime(2026, 3, 1);
    final inTrial = Subscription(
      name: 'Deneme',
      amount: 100,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 2, 20),
      trialEndDate: DateTime(2026, 3, 20),
    );
    final result = summarize([inTrial, sub(amount: 30)], 'TRY', now: now);
    expect(result.count, 1);
    expect(result.trialCount, 1);
    expect(result.monthlyTotal, 30);
  });

  test('değişken tutarlı kayıtlar toplama girmez ama ayrıca sayılır', () {
    final variable = Subscription(
      name: 'Elektrik',
      amount: 0,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 1, 1),
      category: 'Fatura',
      isVariableAmount: true,
    );
    final result = summarize([
      sub(amount: 100, category: 'Müzik'),
      variable,
    ], 'TRY');

    expect(result.monthlyTotal, 100);
    expect(result.yearlyTotal, 1200);
    expect(result.byCategory.containsKey('Fatura'), isFalse);
    expect(result.byCategory['Müzik'], 100);
    expect(result.count, 1);
    expect(result.variableCount, 1);
  });
}
