import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';

Future<ProviderContainer> makeContainer(Map<String,Object> initial) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('kayit yoksa varsayilan 1 gun', () async {
    final c = await makeContainer({});
    expect(c.read(reminderDaysProvider), 1);
  });

  test('kayıtlı değer okunur', () async {
    final c = await makeContainer({'reminder_days_before': 3});
    expect(c.read(reminderDaysProvider), 3);
  });

  test('bozuk kayıt varsayılana döner', () async {
    final c = await makeContainer({'reminder_days_before': 42});
    expect(c.read(reminderDaysProvider), 1);
  });
  test('set değeri günceller ve kalıcı yazar', () async {
    final c = await makeContainer({});
    await c.read(reminderDaysProvider.notifier).set(7);

    expect(c.read(reminderDaysProvider), 7);
    final prefs = c.read(sharedPreferencesProvider);
    expect(prefs.getInt('reminder_days_before'), 7);
  });

  test('geçersiz değer yok sayılır', () async {
    final c = await makeContainer({});
    await c.read(reminderDaysProvider.notifier).set(5);
    expect(c.read(reminderDaysProvider), 1);
  });
}
/*SharedPreferences.setMockInitialValues testte gerçek telefon yerine bellekte sahte bir depo kurar.
 ProviderContainer, ekran olmadan Riverpod'u tek başına çalıştırmamızı sağlar.
 Böylece beş durumu (varsayılan, okuma, bozuk veri, yazma, geçersiz değer) arayüze geçmeden doğrularız. addTearDown, her testten sonra container'ı temizler. */