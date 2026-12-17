import '../../subscriptions/domain/billing_period.dart';

/// Fatura veya makbuz metninden ayrıştırılan alanlar.
/// Yalnızca metinde bulunabilen alanlar dolu döner.
class ScannedBill {
  const ScannedBill({
    this.name,
    this.category,
    this.website,
    this.currency,
    this.amount,
    this.date,
    this.period,
    this.variableAmount = false,
  });

  final String? name;
  final String? category;
  final String? website;

  /// Desteklenen kodlar: 'TRY', 'USD', 'EUR'.
  final String? currency;
  final double? amount;

  /// Yalnızca gün (saat 00:00).
  final DateTime? date;

  /// Bulunamazsa null (form varsayılanı aylık).
  final BillingPeriod? period;

  /// Elektrik/su/doğalgaz gibi değişken tutarlı kurum faturası eşleştiyse true.
  final bool variableAmount;

  bool get isEmpty => name == null && amount == null && date == null;
}
