import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/notifications/domain/reminder_schedule.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('upcomingReminders', () {
    test('hatırlatma ödemeden bir gün önce sabah 9\'da gelir', () {
      final reminders = upcomingReminders(
        startDate: DateTime(2026, 1, 15),
        period: BillingPeriod.monthly,
        now: DateTime(2026, 11, 28, 10),
        count: 2,
      );

      expect(reminders.first.paymentDate, DateTime(2026, 12, 15));
      expect(reminders.first.remindAt, DateTime(2026, 12, 14, 9));
      expect(reminders[1].remindAt, DateTime(2027, 1, 14, 9));
    });

    test('saati geçmiş hatırlatma atlanır', () {
      final reminders = upcomingReminders(
        startDate: DateTime(2026, 1, 15),
        period: BillingPeriod.monthly,
        now: DateTime(2026, 12, 14, 10),
        count: 1,
      );

      expect(reminders.single.paymentDate, DateTime(2027, 1, 15));
    });

    test('ayın birindeki ödeme için hatırlatma önceki aya düşer', () {
      final reminders = upcomingReminders(
        startDate: DateTime(2026, 1, 1),
        period: BillingPeriod.monthly,
        now: DateTime(2026, 11, 28, 10),
        count: 1,
      );

      expect(reminders.single.paymentDate, DateTime(2026, 12, 1));
      expect(reminders.single.remindAt, DateTime(2026, 11, 30, 9));
    });

    test('istenen sayıda hatırlatma döner', () {
      final reminders = upcomingReminders(
        startDate: DateTime(2026, 1, 5),
        period: BillingPeriod.weekly,
        now: DateTime(2026, 11, 28, 10),
        count: 3,
      );

      expect(reminders, hasLength(3));
    });
  });

  group('paymentReminderBody', () {
    test('değişken kaydın bildirim gövdesi tutar içermez', () {
      final variable = Subscription(
        name: 'Elektrik',
        amount: 0,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        isVariableAmount: true,
      );
      final body = paymentReminderBody(variable, DateTime(2026, 12, 20));
      expect(body, 'Fatura günü · ${formatDate(DateTime(2026, 12, 20))}');
      expect(body.contains('₺'), isFalse);
    });

    test('sabit kaydın bildirim gövdesi tutar ve tarihi içerir', () {
      final fixed = Subscription(
        name: 'Netflix',
        amount: 229.99,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
      );
      final body = paymentReminderBody(fixed, DateTime(2026, 12, 20));
      expect(
        body,
        '${formatMoney(229.99, 'TRY')} · ${formatDate(DateTime(2026, 12, 20))}',
      );
    });
  });
}