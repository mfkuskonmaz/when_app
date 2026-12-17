import 'package:intl/intl.dart';

import '../../features/subscriptions/domain/subscription.dart';

String formatMoney(double amount, String currency) {
  return NumberFormat.simpleCurrency(locale: 'tr_TR' , name: currency)
      .format(amount);
}

String amountLabel(Subscription s) =>
    s.isVariableAmount ? 'Tutar değişken' : formatMoney(s.amount, s.currency);

/// Yüzde değişimi okunur yazar: "↑ %15" (zam) ya da "↓ %8" (indirim).
String percentChangeLabel(double percent) {
  final rounded = percent.abs().round();
  final text = rounded == 0 ? '<%1' : '%$rounded';
  return percent > 0 ? '↑ $text' : '↓ $text';
}

String formatDate(DateTime date) {
  return DateFormat('d MMM y', 'tr_TR').format(date);
}

String daysLeftLabel(int days) {
  if (days <= 0) return 'Bugün';
  if (days == 1) return 'Yarın';
  return '$days gün kaldı';
}

String formatMonth(DateTime date) {
  return DateFormat('LLLL y', 'tr_TR').format(date);
}