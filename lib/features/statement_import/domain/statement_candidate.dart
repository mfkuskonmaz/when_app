import '../../subscriptions/domain/billing_period.dart';
import '../../subscriptions/domain/subscription.dart';

/// Kredi kartı ekstresinde tespit edilen tek bir abonelik/fatura adayı.
class StatementCandidate {
  const StatementCandidate({
    required this.name,
    required this.amount,
    required this.currency,
    required this.date,
    required this.category,
    required this.rawLine,
    this.website,
    this.period = BillingPeriod.monthly,
    this.variableAmount = false,
    this.alreadyExists = false,
  });

  final String name;
  final double amount;
  final String currency;
  final DateTime date;
  final String category;
  final String rawLine;
  final String? website;
  final BillingPeriod period;
  final bool variableAmount;
  final bool alreadyExists;

  StatementCandidate copyWith({bool? alreadyExists}) {
    return StatementCandidate(
      name: name,
      amount: amount,
      currency: currency,
      date: date,
      category: category,
      rawLine: rawLine,
      website: website,
      period: period,
      variableAmount: variableAmount,
      alreadyExists: alreadyExists ?? this.alreadyExists,
    );
  }

  /// Seçilen adayı kaydedilecek [Subscription] nesnesine dönüştürür.
  Subscription toSubscription() {
    return Subscription(
      name: name,
      amount: variableAmount ? 0 : amount,
      currency: currency,
      period: period,
      startDate: date,
      category: category,
      website: website,
      isVariableAmount: variableAmount,
    );
  }
}
