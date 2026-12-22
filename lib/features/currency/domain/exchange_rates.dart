import '../../subscriptions/domain/subscription.dart';

/// Uygulamanın desteklediği para birimleri.
const supportedCurrencies = ['TRY', 'USD', 'EUR', 'GBP'];

/// Belirli bir günün kurları; her değer 1 euronun karşılığıdır.
class ExchangeRates {
  const ExchangeRates({
    required this.date,
    required this.fetchedAt,
    required this.perEuro,
  });

  final DateTime date;
  final DateTime fetchedAt;
  final Map<String, double> perEuro;

  /// Kurlardan biri yoksa null döner.
  double? convert(double amount, String from, String to) {
    if (from == to) return amount;
    final a = perEuro[from];
    final b = perEuro[to];
    if (a == null || b == null) return null;
    return amount / a * b;
  }

  /// Bozuk ya da eksik veride [FormatException] atar.
  factory ExchangeRates.fromJson(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
  }) {
    final rates = json['rates'];
    final date = json['date'];
    if (rates is! Map || date is! String) {
      throw const FormatException('Kur yanıtı geçersiz');
    }
    final perEuro = <String, double>{'EUR': 1};
    for (final c in supportedCurrencies) {
      if (c == 'EUR') continue;
      final v = rates[c];
      if (v is! num || !v.isFinite || v <= 0) {
        throw FormatException('Kur eksik: $c');
      }
      perEuro[c] = v.toDouble();
    }
    return ExchangeRates(
      date: DateTime.parse(date),
      fetchedAt: fetchedAt,
      perEuro: perEuro,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'fetchedAt': fetchedAt.toIso8601String(),
        'rates': perEuro,
      };
}

/// Toplama giren ve [target] dışında birimi olan abonelik var mı?
bool needsConversion(List<Subscription> all, String target) => all.any(
      (s) => s.isActive && !s.isVariableAmount && s.currency != target,
    );

/// Tutarları [target] birimine çevrilmiş kopyalar; yalnızca toplam hesabında
/// kullanılır. Bir birimin kuru bilinmiyorsa null döner, çünkü eksik bir
/// toplam göstermek yanıltıcı olur.
List<Subscription>? convertAll(
  List<Subscription> all,
  String target,
  ExchangeRates rates,
) {
  final result = <Subscription>[];
  for (final s in all) {
    final amount = rates.convert(s.amount, s.currency, target);
    if (amount == null) return null;
    result.add(s.copyWith(amount: amount, currency: target));
  }
  return result;
}
