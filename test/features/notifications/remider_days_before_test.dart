import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/notifications/domain/reminder_schedule.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';

void main(){
  final start = DateTime(2026,1,15);
  final now = DateTime(2026,12,10,12);

  PaymentReminder first(int daysBefore) => upcomingReminders(
    startDate: start,
    period: BillingPeriod.monthly,
    now: now,
    daysBefore: daysBefore,
    count: 1,
  ).first;

  test('3 gün önce : ödeme gününden 3 gün önce saat 09:00',(){
    final r = first(3);
    expect(r.paymentDate,DateTime(2026,12,15));
    expect(r.remindAt,DateTime(2026,12,12,9));
  });

  test('0 gün: ödeme günü saat 09:00', () {
    expect(first(0).remindAt, DateTime(2026, 12, 15, 9));
  });

  test('7 gün önce zamanı geçmişse bir sonraki ödemeye geçer', () {
    final r = first(7);
    expect(r.paymentDate, DateTime(2027, 1, 15));
    expect(r.remindAt, DateTime(2027, 1, 8, 9));
  });

  test('başlık seçime göre değişir', () {
    expect(reminderTitle(0, 'Spotify'), 'Bugün ödeme günü: Spotify');
    expect(reminderTitle(1, 'Spotify'), 'Yarın ödeme günü: Spotify');
    expect(reminderTitle(3, 'Spotify'), '3 gün sonra ödeme günü: Spotify');
  });
}