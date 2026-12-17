import '../../../core/utils/formatters.dart';
import '../../subscriptions/domain/subscription.dart';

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
  if (daysLeft <= 0) return 'Deneme bugün bitiyor: $name';
  if (daysLeft == 1) return 'Deneme yarın bitiyor: $name';
  return 'Deneme $daysLeft gün sonra bitiyor: $name';
}

/// Deneme hatırlatmasının bildirim gövdesi.
String trialReminderBody(Subscription s) {
  if (s.isVariableAmount) return 'İptal etmezsen ödemeye başlayacaksın.';
  return 'İptal etmezsen ${formatMoney(s.amount, s.currency)} '
      'ödemeye başlayacaksın.';
}
