import 'dart:math';

import 'billing_period.dart';

/*  Mantık şu: aylıkta başlangıçtan kaç ay geçtiğini (n) bulup "n. ödeme tarihi bu gün mü" diye bakıyoruz.
 Böylece 31 Ocak aboneliğinin Şubat'ta 28'ine düştüğü kural burada da otomatik doğru çalışıyor.*/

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
      DateTime? trialEnd,
    }) {
  var today = _dateOnly(from ?? DateTime.now());
  // Deneme bitmeden ödeme alınmaz: arama denemenin bittiği günden başlar.
  if (trialEnd != null && _dateOnly(trialEnd).isAfter(today)) {
    today = _dateOnly(trialEnd);
  }
  var n = 0;
  var date = occurrenceAt(startDate, period, n);
  while (date.isBefore(today)) {
    n++;
    date = occurrenceAt(startDate, period, n);
  }
  return date;
}

/// [day] günü, aboneliğin bir ödeme günü mü?

bool occursOn(
  DateTime startDate,
  BillingPeriod period,
  DateTime day, {
  DateTime? trialEnd,
}) {
  final start = _dateOnly(startDate);
  final d  = _dateOnly(day);
  if (d.isBefore(start)) return false;
  if (trialEnd != null && d.isBefore(_dateOnly(trialEnd))) return false;

  switch (period) {
    case BillingPeriod.weekly:
      // UTC kullaniyoruz yaz saati uygulamasi gun sayisini bozmasin diye
      final days = DateTime.utc(d.year , d.month, d.day)
          .difference(DateTime.utc(start.year, start.month, start.day));
      return days.inDays % 7 == 0;
    case BillingPeriod.monthly:
      final n = (d.year - start.year  ) * 12 + d.month - start.month;
      return occurrenceAt(start, period, n) == d;
    case BillingPeriod.yearly:
      final n = d.year - start.year;
      return occurrenceAt(start, period, n) == d;
  }
}