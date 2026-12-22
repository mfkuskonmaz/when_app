import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import 'subscription.dart';
/// Deneme süresinin bitmesine kaç gün kaldığını döndürür.
/// Deneme tarihi yoksa ya da geçmişse null döner.

int? trialDaysLeft(Subscription s, DateTime now) {
  final end = s.trialEndDate;
  if (end == null) return null;

  final days = daysBetween(now, end);

  return days < 0 ? null : days;
}
/// Kalan güne göre rozet yazısını üretir.

String trialLabel(int daysLeft) {
  if (daysLeft <= 0) return currentL10n.trialEndsToday;
  if (daysLeft == 1) return currentL10n.trialEndsTomorrow;
  return currentL10n.trialEndsIn(daysLeft);
}
