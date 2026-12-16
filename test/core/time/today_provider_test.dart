import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/time/today_provider.dart';

void main() {
  test('bugünü saatsiz verir, gün değişince yeniler', () {
    var now = DateTime(2026, 5, 10, 23, 58);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);

    expect(container.read(todayProvider), DateTime(2026, 5, 10));

    var notified = 0;
    container.listen(todayProvider, (_, _) => notified++);

    now = DateTime(2026, 5, 10, 23, 59);
    container.read(todayProvider.notifier).refresh();
    expect(notified, 0, reason: 'aynı gün içinde dinleyiciler uyarılmaz');

    now = DateTime(2026, 5, 11, 0, 1);
    container.read(todayProvider.notifier).refresh();
    expect(container.read(todayProvider), DateTime(2026, 5, 11));
    expect(notified, 1);
  });
}
