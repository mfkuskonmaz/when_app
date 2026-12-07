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
/// Kalan güne göre rozet yazısını üretir.

String trialLabel(int daysLeft) {
  if (daysLeft <= 0) return 'Deneme bugün bitiyor';
  if (daysLeft == 1) return 'Deneme yarın bitiyor';
  return 'Deneme $daysLeft gün sonra bitiyor';
}