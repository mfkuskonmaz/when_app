import 'package:intl/intl.dart';

import '../../features/subscriptions/domain/subscription.dart';

String formatMoney(double amount, String currency) {
  return NumberFormat.simpleCurrency(locale: 'tr_TR' , name: currency)
      .format(amount);
}

String amountLabel(Subscription s) =>
    s.isVariableAmount ? 'Tutar değişken' : formatMoney(s.amount, s.currency);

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