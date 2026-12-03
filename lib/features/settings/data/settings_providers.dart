import 'package:flutter_riverpod/flutter_riverpod.dart';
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