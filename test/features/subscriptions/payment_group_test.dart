import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/subscriptions/domain/payment_group.dart';

void main() {
  test('7 güne kadar olan ödeme bu haftadır', () {
    final today = DateTime(2026, 12, 10);
    expect(paymentGroupFor(today, today), PaymentGroup.thisWeek);
    expect(
      paymentGroupFor(today, DateTime(2026, 12, 17)),
      PaymentGroup.thisWeek,
    );
    expect(
      paymentGroupFor(today, DateTime(2026, 12, 18)),
      PaymentGroup.thisMonth,
    );
  });

  test('yıl sınırını aşan yakın ödeme bu haftadır', () {
    expect(
      paymentGroupFor(DateTime(2026, 12, 31), DateTime(2027, 1, 3)),
      PaymentGroup.thisWeek,
    );
  });

  test('sonraki ay ve sonraki yılın aynı ayı daha sonradır', () {
    final today = DateTime(2026, 12, 10);
    expect(paymentGroupFor(today, DateTime(2027, 1, 5)), PaymentGroup.later);
    expect(paymentGroupFor(today, DateTime(2027, 12, 20)), PaymentGroup.later);
  });
}
