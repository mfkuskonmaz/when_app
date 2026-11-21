import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/payment_schedule.dart';

void main() {
  group('nextPaymentDate', () {
    test('ay sonu: 31 Ocak aboneliği Şubat\'ta 28\'ine düşer', () {
      final result = nextPaymentDate(
        DateTime(2026, 1, 31),
        BillingPeriod.monthly,
        from: DateTime(2026, 2, 1),
      );
      expect(result, DateTime(2026, 2, 28));
    });

    test('ay sonu: Mart\'ta tekrar 31\'ine döner (kayma yok)', () {
      final result = nextPaymentDate(
        DateTime(2026, 1, 31),
        BillingPeriod.monthly,
        from: DateTime(2026, 3, 1),
      );
      expect(result, DateTime(2026, 3, 31));
    });

    test('ödeme günü bugünse bugün döner', () {
      final result = nextPaymentDate(
        DateTime(2026, 1, 15),
        BillingPeriod.monthly,
        from: DateTime(2026, 3, 15),
      );
      expect(result, DateTime(2026, 3, 15));
    });

    test('başlangıç gelecekteyse başlangıç döner', () {
      final result = nextPaymentDate(
        DateTime(2026, 12, 1),
        BillingPeriod.monthly,
        from: DateTime(2026, 11, 17),
      );
      expect(result, DateTime(2026, 12, 1));
    });

    test('yıl geçişi: Aralık\'tan Ocak\'a', () {
      final result = nextPaymentDate(
        DateTime(2026, 12, 15),
        BillingPeriod.monthly,
        from: DateTime(2026, 12, 16),
      );
      expect(result, DateTime(2027, 1, 15));
    });

    test('haftalık: 7 gün sonrası', () {
      final result = nextPaymentDate(
        DateTime(2026, 1, 5),
        BillingPeriod.weekly,
        from: DateTime(2026, 1, 6),
      );
      expect(result, DateTime(2026, 1, 12));
    });

    test('yıllık: 29 Şubat aboneliği artık olmayan yılda 28\'ine düşer', () {
      final result = nextPaymentDate(
        DateTime(2024, 2, 29),
        BillingPeriod.yearly,
        from: DateTime(2025, 3, 1),
      );
      expect(result, DateTime(2026, 2, 28));
    });

    test('yıllık: artık yılda tekrar 29 Şubat olur', () {
      final result = nextPaymentDate(
        DateTime(2024, 2, 29),
        BillingPeriod.yearly,
        from: DateTime(2028, 1, 1),
      );
      expect(result, DateTime(2028, 2, 29));
    });
  });
}