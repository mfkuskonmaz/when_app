import '../../subscriptions/domain/billing_period.dart';
import '../../subscriptions/domain/subscription.dart';

const _weeksPerYear = 52;

/// Aboneliğin aylık karşılığı (haftalık ve yıllık aylığa çevrilir).
double monthlyCost(Subscription s) {
  switch (s.period) {
    case BillingPeriod.weekly:
      return s.amount * _weeksPerYear / 12;
    case BillingPeriod.monthly:
      return s.amount;
    case BillingPeriod.yearly:
      return s.amount / 12;
  }
}

/// Aboneliğin yıllık karşılığı.
double yearlyCost(Subscription s) {
  switch (s.period) {
    case BillingPeriod.weekly:
      return s.amount * _weeksPerYear;
    case BillingPeriod.monthly:
      return s.amount * 12;
    case BillingPeriod.yearly:
      return s.amount;
  }
}

class SpendingSummary {
  const SpendingSummary({
    required this.monthlyTotal,
    required this.yearlyTotal,
    required this.byCategory,
    required this.count,
  });

  final double monthlyTotal;
  final double yearlyTotal;

  /// Kategori adı → aylık karşılık toplamı.
  final Map<String, double> byCategory;
  final int count;
}

/// Sadece aktif ve seçili para birimindeki abonelikleri özetler.
SpendingSummary summarize(List<Subscription> all, String currency) {
  final items =
  all.where((s) => s.isActive && s.currency == currency).toList();

  var monthly = 0.0;
  var yearly = 0.0;
  final byCategory = <String, double>{};

  for (final s in items) {
    final m = monthlyCost(s);
    monthly += m;
    yearly += yearlyCost(s);
    byCategory[s.category] = (byCategory[s.category] ?? 0) + m;
  }

  return SpendingSummary(
    monthlyTotal: monthly,
    yearlyTotal: yearly,
    byCategory: byCategory,
    count: items.length,
  );
}