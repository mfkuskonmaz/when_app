import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/time/today_provider.dart';
import '../../settings/data/settings_providers.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/domain/subscription.dart';
import '../domain/exchange_rates.dart';

/// Toplamların gösterileceği para birimi; null ise birimler ayrı gösterilir
/// ve internete hiç çıkılmaz.
class TotalCurrencyNotifier extends Notifier<String?> {
  static const _key = 'total_currency';

  @override
  String? build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return supportedCurrencies.contains(saved) ? saved : null;
  }

  Future<void> set(String? currency) async {
    state = currency;
    final prefs = ref.read(sharedPreferencesProvider);
    if (currency == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, currency);
    }
  }
}

final totalCurrencyProvider = NotifierProvider<TotalCurrencyNotifier, String?>(
  TotalCurrencyNotifier.new,
);

/// Kurları indirir. İstekte yalnızca para birimi kodları bulunur.
typedef RatesFetcher = Future<Map<String, dynamic>> Function();

final ratesFetcherProvider = Provider<RatesFetcher>(
  (ref) => () async {
    // Avrupa Merkez Bankası'nın günlük kurları.
    final uri = Uri.https('api.frankfurter.dev', '/v1/latest', {
      'base': 'EUR',
      'symbols': supportedCurrencies.where((c) => c != 'EUR').join(','),
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw http.ClientException('HTTP ${res.statusCode}', uri);
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  },
);

typedef RatesState = ({ExchangeRates? rates, bool failed});

/// Son kurları saklar ve eskidiğinde yeniler. Bağlantı yoksa saklanan kur
/// kullanılmaya devam eder; ekranda kurun tarihi yazar.
class ExchangeRatesNotifier extends Notifier<RatesState> {
  static const _key = 'exchange_rates';
  static const _maxAge = Duration(hours: 6);

  bool _fetching = false;

  @override
  RatesState build() {
    ref.watch(todayProvider);
    if (ref.watch(totalCurrencyProvider) == null) {
      return (rates: null, failed: false);
    }
    Future.microtask(refreshIfStale);
    return (rates: _load(), failed: false);
  }

  ExchangeRates? _load() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return ExchangeRates.fromJson(
        json,
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshIfStale() async {
    if (!ref.mounted || _fetching) return;
    if (ref.read(totalCurrencyProvider) == null) return;
    final now = ref.read(clockProvider)();
    final current = state.rates;
    if (current != null && now.difference(current.fetchedAt).abs() < _maxAge) {
      return;
    }
    _fetching = true;
    try {
      final rates = ExchangeRates.fromJson(
        await ref.read(ratesFetcherProvider)(),
        fetchedAt: now,
      );
      if (!ref.mounted) return;
      await ref
          .read(sharedPreferencesProvider)
          .setString(_key, jsonEncode(rates.toJson()));
      // İstek sürerken ayar kapatıldıysa kur gösterilmez.
      if (!ref.mounted || ref.read(totalCurrencyProvider) == null) return;
      state = (rates: rates, failed: false);
    } catch (error) {
      debugPrint('Kur alınamadı: $error');
      if (ref.mounted) state = (rates: state.rates, failed: true);
    } finally {
      _fetching = false;
    }
  }
}

final exchangeRatesProvider =
    NotifierProvider<ExchangeRatesNotifier, RatesState>(
  ExchangeRatesNotifier.new,
);

/// Toplam ekranlarının ortak girdisi.
class TotalsView {
  const TotalsView({this.converted, this.rateDate, this.failed = false});

  /// Tek birime çevrilmiş abonelikler; çeviri gerekmiyorsa ya da kur yoksa
  /// null'dur ve birimler ayrı gösterilir.
  final List<Subscription>? converted;
  final DateTime? rateDate;

  /// Çeviri gerekiyordu ama hiç kur alınamadı.
  final bool failed;
}

final totalsViewProvider = Provider<TotalsView>((ref) {
  final target = ref.watch(totalCurrencyProvider);
  final all = ref.watch(subscriptionsProvider).asData?.value;
  if (target == null || all == null || !needsConversion(all, target)) {
    return const TotalsView();
  }
  final state = ref.watch(exchangeRatesProvider);
  final rates = state.rates;
  final converted = rates == null ? null : convertAll(all, target, rates);
  return TotalsView(
    converted: converted,
    rateDate: converted == null ? null : rates!.date,
    failed: converted == null && state.failed,
  );
});
