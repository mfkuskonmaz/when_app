import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/logos/data/logo_fetcher.dart';
import 'package:when_app/features/logos/data/logo_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

class _RecordingFetcher implements LogoFetcher {
  final domains = <String>[];

  @override
  Future<Uint8List?> fetch(String domain) async {
    domains.add(domain);
    return null;
  }
}

Future<(ProviderContainer, SharedPreferences, _RecordingFetcher)> make(
  Map<String, Object> initial,
) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final fetcher = _RecordingFetcher();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final c = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      logoFetcherProvider.overrideWithValue(fetcher),
      databaseProvider.overrideWithValue(db),
      subscriptionsProvider.overrideWith(
        (ref) => Stream.value([
          Subscription(
            id: 1,
            name: 'Kendi2',
            amount: 1,
            period: BillingPeriod.monthly,
            startDate: DateTime(2026, 1, 1),
          ),
        ]),
      ),
    ],
  );
  addTearDown(c.dispose);
  return (c, prefs, fetcher);
}

void main() {
  test('varsayılan null, set kalıcı', () async {
    final (c, prefs, _) = await make({});
    expect(c.read(logoLookupProvider), isNull);

    await c.read(logoLookupProvider.notifier).set(true);

    expect(c.read(logoLookupProvider), isTrue);
    expect(prefs.getBool('logo_lookup'), isTrue);
  });

  test('izin yokken senkron hiç fetch çağırmaz', () async {
    final (c, _, fetcher) = await make({});
    c.listen(logoSyncProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(fetcher.domains, isEmpty);

    await c.read(logoLookupProvider.notifier).set(false);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(fetcher.domains, isEmpty);
  });

  test('izin verilince toplu indirme tetiklenir', () async {
    final (c, _, fetcher) = await make({});
    c.listen(logoSyncProvider, (_, _) {});
    await c.read(logoLookupProvider.notifier).set(true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(fetcher.domains, ['kendi2.com']);
  });
}
