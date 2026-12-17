import '../../../core/utils/dates.dart';
import '../../stats/domain/spending_stats.dart';
import 'payment_schedule.dart';
import 'subscription.dart';
import 'trial.dart';

/// Ana sayfadaki özet kartının verisi. Yalnızca aktif abonelikleri kapsar.
class HomeSummary {
  const HomeSummary({
    required this.monthlyTotals,
    required this.activeCount,
    required this.nextInDays,
    this.trialCount = 0,
  });

  /// Para birimi → aylık toplam. Farklı birimler toplanmaz.
  final Map<String, double> monthlyTotals;
  final int activeCount;

  /// En yakın ödemeye kalan gün; aktif abonelik yoksa null.
  final int? nextInDays;

  /// Denemesi süren (toplama girmeyen) aktif abonelik sayısı.
  final int trialCount;
}

HomeSummary buildHomeSummary(List<Subscription> all, DateTime now) {
  final active = all.where((s) => s.isActive).toList();
  final currencies = active
      .where((s) => !s.isVariableAmount)
      .map((s) => s.currency)
      .toSet()
      .toList()
    ..sort();
  DateTime? nearest;
  for (final s in active) {
    final next = nextPaymentDate(
      s.startDate,
      s.period,
      from: now,
      trialEnd: s.trialEndDate,
    );
    if (nearest == null || next.isBefore(nearest)) nearest = next;
  }

  return HomeSummary(
    monthlyTotals: {
      for (final c in currencies) c: summarize(all, c, now: now).monthlyTotal,
    },
    activeCount: active.length,
    nextInDays: nearest == null ? null : daysBetween(now, nearest),
    trialCount: active.where((s) => trialDaysLeft(s, now) != null).length,
  );
}
