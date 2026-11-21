import 'dart:math';

import 'billing_period.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

DateTime _addMonths(DateTime start, int months) {
  final total = start.month - 1 + months;
  final year = start.year + total ~/ 12;
  final month = total % 12 + 1;
  final day = min(start.day, _daysInMonth(year, month));
  return DateTime(year, month, day);
}

/// Başlangıç tarihinden itibaren n. ödeme tarihi (n = 0 başlangıcın kendisi).
DateTime occurrenceAt(DateTime startDate, BillingPeriod period, int n) {
  final start = _dateOnly(startDate);
  switch (period) {
    case BillingPeriod.weekly:
      return DateTime(start.year, start.month, start.day + 7 * n);
    case BillingPeriod.monthly:
      return _addMonths(start, n);
    case BillingPeriod.yearly:
      return _addMonths(start, 12 * n);
  }
}

/// [from] gününe eşit ya da sonrasındaki ilk ödeme tarihi.
/// [from] verilmezse bugün kullanılır (test için dışarıdan verilebilir).
DateTime nextPaymentDate(
    DateTime startDate,
    BillingPeriod period, {
      DateTime? from,
    }) {
  final today = _dateOnly(from ?? DateTime.now());
  var n = 0;
  var date = occurrenceAt(startDate, period, n);
  while (date.isBefore(today)) {
    n++;
    date = occurrenceAt(startDate, period, n);
  }
  return date;
}