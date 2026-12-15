import '../../stats/domain/spending_stats.dart';
import 'payment_schedule.dart';
import 'subscription.dart';

/// Ana sayfadaki özet kartının verisi. Yalnızca aktif abonelikleri kapsar.
class HomeSummary {
  const HomeSummary({
    required this.monthlyTotals,
    required this.activeCount,
    required this.nextInDays,
  });

  /// Para birimi → aylık toplam. Farklı birimler toplanmaz.
  final Map<String, double> monthlyTotals;
  final int activeCount;

  /// En yakın ödemeye kalan gün; aktif abonelik yoksa null.
  final int? nextInDays;
}

HomeSummary buildHomeSummary(List<Subscription> all, DateTime now) {
  final active = all.where((s) => s.isActive).toList();
  final currencies = active.map((s) => s.currency).toSet().toList()..sort();
  final today = DateTime(now.year, now.month, now.day);

  DateTime? nearest;
  for (final s in active) {
    final next = nextPaymentDate(s.startDate, s.period, trialEnd: s.trialEndDate);
    if (nearest == null || next.isBefore(nearest)) nearest = next;
  }

  return HomeSummary(
    monthlyTotals: {
      for (final c in currencies) c: summarize(all, c, now: now).monthlyTotal,
    },
    activeCount: active.length,
    nextInDays: nearest?.difference(today).inDays,
  );
}
