import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
    (ref) => throw UnimplementedError('main.dart icerisinde override edilmeli'),
);

// Odemeden kac gun once hatirlatilacagi. 0 = odeme gunu.
class ReminderDaysNotifier extends Notifier<int> {
  static const _key = 'reminder_days_before';
  static const options = [0, 1, 3, 7];
  static const defaultDays = 1;

  @override
  int build() {
    final saved = ref.watch(sharedPreferencesProvider).getInt(_key);
    return options.contains(saved) ? saved! : defaultDays;
  }

  Future<void> set(int days) async {
    if (!options.contains(days)) return;
    state = days;
    await ref.read(sharedPreferencesProvider).setInt(_key, days);
  }
}
final reminderDaysProvider = NotifierProvider<ReminderDaysNotifier , int>(
  ReminderDaysNotifier.new,
);
// Internetten logo aranmasina izin. null = kullanici henuz karar vermedi.
class LogoLookupNotifier extends Notifier<bool?> {
  static const _key = 'logo_lookup';

  @override
  bool? build() => ref.watch(sharedPreferencesProvider).getBool(_key);

  Future<void> set(bool v) async {
    state = v;
    await ref.read(sharedPreferencesProvider).setBool(_key, v);
  }
}

final logoLookupProvider = NotifierProvider<LogoLookupNotifier, bool?>(
  LogoLookupNotifier.new,
);

// Uygulama açılışında ve arka plandan dönüşte biyometrik/ekran kilidi ister.
class BiometricLockNotifier extends Notifier<bool> {
  static const _key = 'biometric_lock';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}

final biometricLockProvider = NotifierProvider<BiometricLockNotifier, bool>(
  BiometricLockNotifier.new,
);

// Her ayın 1'inde sabah 09:00'da aylık özet bildirimi gönderilmesi.
class MonthlySummaryNotificationNotifier extends Notifier<bool> {
  static const _key = 'monthly_summary_notification';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}

final monthlySummaryNotificationProvider =
    NotifierProvider<MonthlySummaryNotificationNotifier, bool>(
  MonthlySummaryNotificationNotifier.new,
);

// Uygulama teması: sistem, açık veya koyu.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
