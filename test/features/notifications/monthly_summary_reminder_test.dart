import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/notifications/domain/monthly_summary_reminder.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

Subscription _sub({
  String name = 'Netflix',
  double amount = 200,
  String currency = 'TRY',
  BillingPeriod period = BillingPeriod.monthly,
  DateTime? startDate,
  bool isActive = true,
  bool isVariableAmount = false,
  DateTime? trialEndDate,
}) =>
    Subscription(
      name: name,
      amount: amount,
      currency: currency,
      period: period,
      startDate: startDate ?? DateTime(2026, 1, 15),
      isActive: isActive,
      isVariableAmount: isVariableAmount,
      trialEndDate: trialEndDate,
    );

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('upcomingMonthlySummaries', () {
    test('aktif abonelik yoksa boş liste döner', () {
      expect(
        upcomingMonthlySummaries(
          [_sub(isActive: false)],
          now: DateTime(2026, 12, 17, 12),
        ),
        isEmpty,
      );
    });

    test('ayın 1i saat 09:00 geçtiyse gelecek aydan başlar', () {
      final list = upcomingMonthlySummaries(
        [_sub(amount: 200), _sub(name: 'Spotify', amount: 100)],
        now: DateTime(2026, 12, 17, 12),
        count: 2,
      );

      expect(list, hasLength(2));
      expect(list.first.remindAt, DateTime(2027, 1, 1, 9));
      expect(list.first.title, 'Ocak 2027 özeti');
      expect(
        list.first.body,
        'Bu ay 2 ödeme: ${formatMoney(300, 'TRY')}',
      );
      expect(list[1].remindAt, DateTime(2027, 2, 1, 9));
      expect(list[1].title, 'Şubat 2027 özeti');
    });

    test('ayın 1i saat 09:00dan önceyse o ay da dahil edilir', () {
      final list = upcomingMonthlySummaries(
        [_sub(amount: 150)],
        now: DateTime(2027, 1, 1, 8, 30),
        count: 1,
      );

      expect(list.single.remindAt, DateTime(2027, 1, 1, 9));
      expect(list.single.title, 'Ocak 2027 özeti');
    });

    test('yıllık ek ödeme olan ayda geçen aya göre fark gösterilir', () {
      final list = upcomingMonthlySummaries(
        [
          _sub(name: 'Netflix', amount: 200),
          _sub(
            name: 'Domain',
            amount: 500,
            period: BillingPeriod.yearly,
            startDate: DateTime(2026, 2, 10),
          ),
        ],
        now: DateTime(2026, 12, 17, 12),
        count: 3,
      );

      // Ocak: 200 (Aralık da 200 -> fark yok)
      expect(list[0].body, 'Bu ay 1 ödeme: ${formatMoney(200, 'TRY')}');
      // Şubat: 700 (Ocak 200 -> +500)
      expect(
        list[1].body,
        'Bu ay 2 ödeme: ${formatMoney(700, 'TRY')} · '
        'Geçen aya göre +${formatMoney(500, 'TRY')}',
      );
      // Mart: 200 (Şubat 700 -> -500)
      expect(
        list[2].body,
        'Bu ay 1 ödeme: ${formatMoney(200, 'TRY')} · '
        'Geçen aya göre -${formatMoney(500, 'TRY')}',
      );
    });

    test('değişken fatura toplamı bozmaz, ayrıca belirtilir', () {
      final list = upcomingMonthlySummaries(
        [
          _sub(name: 'Netflix', amount: 200),
          _sub(name: 'Elektrik', amount: 0, isVariableAmount: true),
        ],
        now: DateTime(2026, 12, 17, 12),
        count: 1,
      );

      expect(
        list.single.body,
        'Bu ay 1 ödeme: ${formatMoney(200, 'TRY')} (+1 değişken fatura)',
      );
    });

    test('yalnızca değişken fatura varsa 0 TL yazmaz', () {
      final list = upcomingMonthlySummaries(
        [_sub(name: 'Elektrik', amount: 0, isVariableAmount: true)],
        now: DateTime(2026, 12, 17, 12),
        count: 1,
      );

      expect(list.single.body, 'Bu ay 1 değişken fatura günü var.');
      expect(list.single.body.contains('₺'), isFalse);
    });

    test('çoklu para birimi ayrı gösterilir', () {
      final list = upcomingMonthlySummaries(
        [
          _sub(name: 'Netflix', amount: 200, currency: 'TRY'),
          _sub(name: 'ChatGPT', amount: 20, currency: 'USD'),
        ],
        now: DateTime(2026, 12, 17, 12),
        count: 1,
      );

      expect(
        list.single.body,
        'Bu ay 2 ödeme: ${formatMoney(200, 'TRY')} · ${formatMoney(20, 'USD')}',
      );
    });
  });
}
