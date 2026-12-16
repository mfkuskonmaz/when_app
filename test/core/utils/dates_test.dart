import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/utils/dates.dart';

void main() {
  test('aynı gün 0, saatler yok sayılır', () {
    expect(daysBetween(DateTime(2026, 3, 1, 23, 59), DateTime(2026, 3, 1, 0, 1)), 0);
  });

  test('ileri ve geri gün farkı', () {
    expect(daysBetween(DateTime(2026, 3, 1), DateTime(2026, 3, 4)), 3);
    expect(daysBetween(DateTime(2026, 3, 4), DateTime(2026, 3, 1)), -3);
  });

  test('yaz saati geçişini kapsayan aralık tam gün sayılır', () {
    // Avrupa'da 29 Mart 2026 gecesi saat ileri alınır (23 saatlik gün).
    expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
    // ABD'de 1 Kasım 2026 gecesi saat geri alınır (25 saatlik gün).
    expect(daysBetween(DateTime(2026, 10, 31), DateTime(2026, 11, 2)), 2);
  });
}
