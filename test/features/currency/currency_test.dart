import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/core/time/today_provider.dart';
import 'package:when_app/features/currency/data/currency_providers.dart';
import 'package:when_app/features/currency/domain/exchange_rates.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../../helpers/pump_app.dart';

Map<String, dynamic> _json() => {
      'date': '2026-12-22',
      'rates': <String, dynamic>{'TRY': 50.0, 'USD': 1.25, 'GBP': 0.8},
    };

Subscription _sub(String name, double amount, String currency, int days) {
  final now = DateTime.now();
  return Subscription(
    id: name.hashCode,
    name: name,
    amount: amount,
    currency: currency,
    period: BillingPeriod.monthly,
    startDate: DateTime(now.year, now.month, now.day + days),
  );
}

final _subs = [_sub('Netflix', 200, 'TRY', 2), _sub('Claude', 20, 'USD', 3)];

void main() {
  final rates = ExchangeRates.fromJson(_json(), fetchedAt: DateTime(2026));

  test('kur çapraz birimler arasında çevrilir', () {
    expect(rates.convert(20, 'USD', 'TRY'), closeTo(800, 1e-9));
    expect(rates.convert(800, 'TRY', 'USD'), closeTo(20, 1e-9));
    expect(rates.convert(10, 'EUR', 'GBP'), closeTo(8, 1e-9));
    expect(rates.convert(5, 'JPY', 'TRY'), isNull);
  });

  test('eksik ya da geçersiz kur reddedilir', () {
    for (final bad in [null, 0, -1, 'x']) {
      final json = _json();
      (json['rates'] as Map)['USD'] = bad;
      expect(
        () => ExchangeRates.fromJson(json, fetchedAt: DateTime(2026)),
        throwsFormatException,
      );
    }
  });

  test('birimi bilinmeyen abonelik varsa eksik toplam üretilmez', () {
    expect(convertAll([_sub('A', 1, 'JPY', 1)], 'TRY', rates), isNull);
  });

  group('kur yenileme', () {
    late int calls;
    late bool online;
    var now = DateTime(2026, 12, 23, 10);

    Future<ProviderContainer> start(Map<String, Object> prefs) async {
      SharedPreferences.setMockInitialValues(prefs);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider
              .overrideWithValue(await SharedPreferences.getInstance()),
          clockProvider.overrideWithValue(() => now),
          ratesFetcherProvider.overrideWithValue(() async {
            calls++;
            if (!online) throw StateError('bağlantı yok');
            return _json();
          }),
        ],
      );
      addTearDown(container.dispose);
      container.listen(exchangeRatesProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);
      return container;
    }

    setUp(() {
      calls = 0;
      online = true;
      now = DateTime(2026, 12, 23, 10);
    });

    test('ayar kapalıyken internete çıkılmaz', () async {
      final c = await start({});
      await c.read(exchangeRatesProvider.notifier).refreshIfStale();
      expect(calls, 0);
    });

    test('taze kur yeniden indirilmez, eskiyince indirilir', () async {
      final c = await start({'total_currency': 'TRY'});
      expect(calls, 1);
      expect(c.read(exchangeRatesProvider).rates!.perEuro['TRY'], 50);
      await c.read(exchangeRatesProvider.notifier).refreshIfStale();
      expect(calls, 1);
      now = now.add(const Duration(hours: 7));
      await c.read(exchangeRatesProvider.notifier).refreshIfStale();
      expect(calls, 2);
    });

    test('bağlantı kesilince saklanan kur kullanılır', () async {
      final c = await start({'total_currency': 'TRY'});
      online = false;
      now = now.add(const Duration(days: 1));
      c.read(todayProvider.notifier).refresh();
      await Future<void>.delayed(Duration.zero);
      expect(calls, 2);
      expect(c.read(exchangeRatesProvider).failed, isTrue);
      expect(c.read(exchangeRatesProvider).rates!.date, DateTime(2026, 12, 22));
    });
  });

  testWidgets('ana sayfa ve özet tek toplam gösterir', (tester) async {
    await pumpApp(
      tester,
      subs: _subs,
      totalCurrency: 'TRY',
      ratesFetcher: () async => _json(),
    );
    expect(find.text('₺1.000,00'), findsOneWidget);
    expect(find.text('22 Ara 2026 kuruyla çevrildi'), findsOneWidget);

    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(find.text('₺1.000,00'), findsWidgets);
    // Tek bir birime de bakılabilir; o zaman kur notu yazmaz.
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();
    expect(find.text('\$20,00'), findsWidgets);
    expect(find.textContaining('kuruyla'), findsNothing);
  });

  testWidgets('kur alınamazsa tutarlar ayrı kalır ve bu söylenir', (
    tester,
  ) async {
    await pumpApp(tester, subs: _subs, totalCurrency: 'TRY');
    expect(find.text('₺200,00'), findsWidgets);
    expect(find.text('Kur alınamadı, tutarlar ayrı gösteriliyor'), findsOne);
  });

  testWidgets('ayarlardan birim seçilince toplam çevrilir', (tester) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, subs: _subs, ratesFetcher: () async => _json());
    expect(find.textContaining('kuruyla'), findsNothing);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('total-currency-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('total-currency-USD')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(find.text('\$25,00'), findsOneWidget);
  });
}
