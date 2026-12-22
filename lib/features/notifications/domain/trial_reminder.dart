import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../subscriptions/domain/trial.dart';

/// Deneme süresi bitmeden önce gönderilecek tek bir hatırlatma.
class TrialReminder {
  const TrialReminder({required this.remindAt, required this.daysLeft});

  final DateTime remindAt;
  final int daysLeft;
}

/// Deneme bitişinden [daysBefore] gün önce, saat [hour] için
/// henüz geçmemiş hatırlatmaları tarih sırasıyla döndürür.
List<TrialReminder> upcomingTrialReminders({
  required DateTime trialEnd,
  required DateTime now,
  List<int> daysBefore = const [7, 3, 1],
  int hour = 9,
}) {
  final reminders = <TrialReminder>[];

  for (final days in daysBefore) {
    // DateTime eksi günleri önceki aya/yıla kendisi taşır.
    final remindAt = DateTime(
      trialEnd.year,
      trialEnd.month,
      trialEnd.day - days,
      hour,
    );
    if (remindAt.isAfter(now)) {
      reminders.add(TrialReminder(remindAt: remindAt, daysLeft: days));
    }
  }

  reminders.sort((a, b) => a.remindAt.compareTo(b.remindAt));
  return reminders;
}

/// Deneme hatırlatmasının bildirim başlığı.
String trialReminderTitle(int daysLeft, String name) {
  return currentL10n.notifTitle(trialLabel(daysLeft), name);
}

/// Deneme hatırlatmasının bildirim gövdesi.
String trialReminderBody(Subscription s) {
  if (s.isVariableAmount) return currentL10n.notifTrialBodyVariable;
  return currentL10n.notifTrialBody(formatMoney(s.amount, s.currency));
}
