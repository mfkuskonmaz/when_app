import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../../subscriptions/domain/billing_period.dart';
import '../../subscriptions/domain/payment_schedule.dart';
import '../../subscriptions/domain/subscription.dart';

class PaymentReminder {
  const PaymentReminder({required this.paymentDate, required this.remindAt});

  final DateTime paymentDate;
  final DateTime remindAt;
}

/// Bir abonelik için, [now]'dan sonraki hatırlatmaları döndürür.
/// Hatırlatma, ödeme gününden [daysBefore] gün önce saat [hour]'da gelir.
/// Saati geçmiş hatırlatmalar atlanır

List<PaymentReminder> upcomingReminders({
  required DateTime startDate,
  required BillingPeriod period,
  required DateTime now,

  int daysBefore = 1,
  int hour = 9,
  int count = 6,
  DateTime? trialEnd,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final result = <PaymentReminder>[];
  final trialDay =
      trialEnd == null ? null : DateTime(trialEnd.year, trialEnd.month, trialEnd.day);

  var n = 0;
  while (result.length < count && n < 10000) {
    final payment = occurrenceAt(startDate, period, n);
    n++ ;
    if (payment.isBefore(today)) continue;
    // Deneme süresindeki ödemeler gerçekleşmez, hatırlatma da gönderilmez.
    if (trialDay != null && payment.isBefore(trialDay)) continue;

    final remindAt = DateTime(
      payment.year,
      payment.month,
      payment.day - daysBefore,
      hour,
    );
    if (remindAt.isAfter(now)) {
      result.add(PaymentReminder(paymentDate: payment, remindAt: remindAt));
    }
  }
  return result;
}

// Bildirim basligini, odemeye kac gun kala geldigine gore uretir.
String reminderTitle(int daysBefore, String name){
  final l10n = currentL10n;
  final label = daysBefore <= 0
      ? l10n.notifDueToday
      : daysBefore == 1
          ? l10n.notifDueTomorrow
          : l10n.notifDueIn(daysBefore);
  return l10n.notifTitle(label, name);
}

/// Ödeme hatırlatmasının bildirim gövdesi.
String paymentReminderBody(Subscription s, DateTime paymentDate) {
  final date = formatDate(paymentDate);
  if (s.isVariableAmount) return '${currentL10n.notifBillDay} · $date';
  return '${formatMoney(s.amount, s.currency)} · $date';
}
