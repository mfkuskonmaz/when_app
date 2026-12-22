import 'package:intl/intl.dart';

import '../../features/subscriptions/domain/subscription.dart';
import '../../l10n/l10n.dart';

// Biçimler uygulamanın etkin dilini izler (bkz. currentLanguage).

String formatMoney(double amount, String currency) {
  return NumberFormat.simpleCurrency(locale: currentLanguage, name: currency)
      .format(amount);
}

String amountLabel(Subscription s) => s.isVariableAmount
    ? currentL10n.variableAmount
    : formatMoney(s.amount, s.currency);

/// Tam sayı yüzdeyi dile göre yazar: "%15", "15%", "15 %".
String formatPercent(int percent) =>
    NumberFormat.percentPattern(currentLanguage).format(percent / 100);

/// Yüzde değişimi okunur yazar: "↑ %15" (zam) ya da "↓ %8" (indirim).
String percentChangeLabel(double percent) {
  final rounded = percent.abs().round();
  final text = rounded == 0 ? '<${formatPercent(1)}' : formatPercent(rounded);
  return percent > 0 ? '↑ $text' : '↓ $text';
}

/// Elle yazılan tutarlarda kullanılan ondalık ayırıcı.
String get decimalSeparator =>
    NumberFormat.decimalPattern(currentLanguage).symbols.DECIMAL_SEP;

String formatDate(DateTime date) =>
    DateFormat.yMMMd(currentLanguage).format(date);

String daysLeftLabel(int days) {
  if (days <= 0) return currentL10n.today;
  if (days == 1) return currentL10n.tomorrow;
  return currentL10n.daysLeft(days);
}

/// Ay ve yıl; ay adı bazı dillerde küçük harfle başladığı için büyütülür.
String formatMonth(DateTime date) {
  final text = DateFormat.yMMMM(currentLanguage).format(date);
  final first = text[0];
  final upper =
      currentLanguage == 'tr' && first == 'i' ? 'İ' : first.toUpperCase();
  return '$upper${text.substring(1)}';
}
