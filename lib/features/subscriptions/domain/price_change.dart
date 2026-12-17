/// Bir aboneliğin tutarındaki tek bir değişiklik.
class PriceChange {
  const PriceChange({
    this.id,
    required this.subscriptionId,
    required this.oldAmount,
    required this.newAmount,
    required this.currency,
    required this.changedAt,
  });

  final int? id;
  final int subscriptionId;
  final double oldAmount;
  final double newAmount;
  final String currency;
  final DateTime changedAt;

  bool get isIncrease => newAmount > oldAmount;

  /// Bu değişikliğin yüzdesi (zamda pozitif, indirimde negatif).
  double get percent => (newAmount - oldAmount) / oldAmount * 100;
}

/// [changes] içindeki değişikliklerden, [since] tarihinden sonra olanları
/// eskiden yeniye sıralı döndürür. [since] verilmezse hepsini döndürür.
List<PriceChange> sortedChanges(List<PriceChange> changes, {DateTime? since}) {
  final list = changes
      .where((c) => since == null || !c.changedAt.isBefore(since))
      .toList()
    ..sort((a, b) => a.changedAt.compareTo(b.changedAt));
  return list;
}

/// Bir aboneliğin değişiklik zincirindeki toplam yüzde değişim: ilk eski
/// fiyattan son yeni fiyata. Değişiklik yoksa null.
double? totalChangePercent(List<PriceChange> changes, {DateTime? since}) {
  final list = sortedChanges(changes, since: since);
  if (list.isEmpty) return null;
  final first = list.first.oldAmount;
  if (first <= 0) return null;
  return (list.last.newAmount - first) / first * 100;
}
