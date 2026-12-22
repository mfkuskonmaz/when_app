import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Brightness;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/app/app.dart';
import 'package:when_app/app/router.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/features/logos/data/logo_fetcher.dart';
import 'package:when_app/features/logos/data/logo_providers.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/currency/data/currency_providers.dart';
import 'package:when_app/features/security/data/biometric_auth_service.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/price_change.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> rescheduleAll(
    List<Subscription> subscriptions, {
    DateTime? now,
    int daysBefore = 1,
    bool monthlySummary = true,
  }) async {}
}

class _FakeLogoFetcher implements LogoFetcher {
  @override
  Future<Uint8List?> fetch(String domain) async => null;
}

class _DefaultBiometricAuthService implements BiometricAuthService {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<AuthOutcome> authenticate({required String reason}) async =>
      AuthOutcome.success;
}

/// Uygulamayı test override'ları ile açar ve oturumu bekler.
Future<void> pumpApp(
  WidgetTester tester, {
  List<Subscription> subs = const [],
  List<PriceChange> priceChanges = const [],
  Brightness platformBrightness = Brightness.light,
  bool biometricLock = false,
  String? language = 'tr',
  String? totalCurrency,
  BiometricAuthService? biometricAuth,
  RatesFetcher? ratesFetcher,
  List overrides = const [],
}) async {
  tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  SharedPreferences.setMockInitialValues({
    if (biometricLock) 'biometric_lock': true,
    'language': ?language,
    'total_currency': ?totalCurrency,
  });
  final prefs = await SharedPreferences.getInstance();
  // Router global olduğu için testler arasında konum sıfırlanır.
  appRouter.go('/');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        subscriptionsProvider.overrideWith((ref) => Stream.value(subs)),
        priceChangesProvider.overrideWith((ref) => Stream.value(priceChanges)),
        logoFetcherProvider.overrideWithValue(_FakeLogoFetcher()),
        notificationServiceProvider.overrideWithValue(
          _FakeNotificationService(),
        ),
        biometricAuthServiceProvider.overrideWithValue(
          biometricAuth ?? _DefaultBiometricAuthService(),
        ),
        // Testler gerçek kur servisine çıkmaz.
        ratesFetcherProvider.overrideWithValue(
          ratesFetcher ?? () async => throw StateError('kur yok'),
        ),
        ...overrides,
      ],
      child: const WhenApp(),
    ),
  );
  await tester.pumpAndSettle();
}
