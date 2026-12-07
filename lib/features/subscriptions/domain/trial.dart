import 'subscription.dart';
/// Deneme süresinin bitmesine kaç gün kaldığını döndürür.
/// Deneme tarihi yoksa ya da geçmişse null döner.

int? trialDaysLeft(Subscription s, DateTime now) {
  final end = s.trialEndDate;
  if (end == null) return null;

  final today = DateTime(now.year, now.month, now.day);
  final endDay = DateTime(end.year, end.month, end.day);
  final days = endDay.difference(today).inDays;

  return days < 0 ? null : days;
}