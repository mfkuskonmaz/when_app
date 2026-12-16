import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Şimdiki zamanı verir; testlerde sabit bir saatle değiştirilir.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Bugünün tarihi (saatsiz). Gün değişince yalnızca [TodayNotifier.refresh]
/// ile güncellenir; uygulama öne geldiğinde çağrılır.
class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => _today();

  DateTime _today() {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// Gün değiştiyse durumu günceller; aynı günse dinleyiciler uyarılmaz.
  void refresh() {
    final today = _today();
    if (today != state) state = today;
  }
}

final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);
