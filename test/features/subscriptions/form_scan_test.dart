import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/app/theme.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/scan/data/scan_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/presentation/subscription_form_page.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;
}

Future<SubscriptionRepository> _pumpScanForm(
  WidgetTester tester, {
  Subscription? existing,
  Future<String?> Function(ScanSource)? picker,
  Future<String> Function(String)? recognizer,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'logo_lookup': false, 'language': 'tr'});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final repo = SubscriptionRepository(db);

  Subscription? saved;
  if (existing != null) {
    saved = await tester.runAsync(() async {
      await repo.add(existing);
      return (await repo.watchAll().first).single;
    });
  }

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('Ana sayfa')),
      ),
      GoRoute(
        path: '/form',
        builder: (context, state) =>
            SubscriptionFormPage(subscription: state.extra as Subscription?),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        priceChangesProvider.overrideWith((ref) => Stream.value(const [])),
        notificationServiceProvider.overrideWithValue(
          _FakeNotificationService(),
        ),
        billImagePickerProvider.overrideWithValue(
          picker ?? (_) async => '/fake/bill.jpg',
        ),
        textRecognizerProvider.overrideWithValue(
          recognizer ?? (_) async => '',
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    ),
  );
  router.push('/form', extra: saved);
  await tester.pumpAndSettle();
  return repo;
}

String _fieldText(WidgetTester tester, Finder fieldFinder) {
  final editable = tester.widget<EditableText>(
    find.descendant(of: fieldFinder, matching: find.byType(EditableText)),
  );
  return editable.controller.text;
}

Future<void> _scanFromGallery(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('scan-button')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Galeri'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('tarama butonu yeni kayıtta görünür', (tester) async {
    await _pumpScanForm(tester);
    expect(find.byKey(const Key('scan-button')), findsOneWidget);
    expect(find.text('Faturayı tara'), findsOneWidget);
  });

  testWidgets('tarama butonu düzenleme modunda görünmez', (tester) async {
    await _pumpScanForm(
      tester,
      existing: Subscription(
        name: 'Netflix',
        amount: 229.99,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
      ),
    );
    expect(find.byKey(const Key('scan-button')), findsNothing);
  });

  testWidgets('Netflix makbuzu formu doldurur ve kontrol mesajı gösterir', (
    tester,
  ) async {
    final repo = await _pumpScanForm(
      tester,
      recognizer: (_) async => '''
Netflix
Üyelik Makbuzu
Toplam: 229,99 TL
Yenileme tarihi: 25.12.2026
''',
    );

    await _scanFromGallery(tester);

    expect(
      _fieldText(tester, find.widgetWithText(TextFormField, 'Ad')),
      'Netflix',
    );
    expect(
      _fieldText(tester, find.byKey(const Key('amount-field'))),
      '229,99',
    );
    expect(find.text('TRY'), findsOneWidget);
    expect(find.text('Eğlence'), findsOneWidget);
    expect(find.text(formatDate(DateTime(2026, 12, 25))), findsOneWidget);
    expect(find.text('Bilgileri kontrol et'), findsOneWidget);

    // Otomatik kayıt yapılmamış olmalı.
    final all = await tester.runAsync(() => repo.watchAll().first);
    expect(all, isEmpty);
  });

  testWidgets('İGDAŞ faturası değişken anahtarını açar', (tester) async {
    await _pumpScanForm(
      tester,
      recognizer: (_) async => '''
IGDAS DOGALGAZ FATURASI
Son Ödeme Tarihi: 28.12.2026
Ödenecek Tutar: 1.450,75 TL
''',
    );

    await _scanFromGallery(tester);

    final tile = tester.widget<SwitchListTile>(
      find.byKey(const Key('variable-switch')),
    );
    expect(tile.value, isTrue);
    expect(find.byKey(const Key('amount-field')), findsNothing);
    expect(find.text('Bilgileri kontrol et'), findsOneWidget);

    // Anahtar kapatılınca okunan tutar hazır bekler.
    await tester.tap(find.byKey(const Key('variable-switch')));
    await tester.pumpAndSettle();
    expect(
      _fieldText(tester, find.byKey(const Key('amount-field'))),
      '1450,75',
    );
  });

  testWidgets('bulunamayan alanlar kullanıcının yazdığını silmez', (
    tester,
  ) async {
    await _pumpScanForm(
      tester,
      recognizer: (_) async => 'Toplam: 150,00 TL',
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Kira');
    await _scanFromGallery(tester);

    expect(
      _fieldText(tester, find.widgetWithText(TextFormField, 'Ad')),
      'Kira',
    );
    expect(_fieldText(tester, find.byKey(const Key('amount-field'))), '150');
    expect(find.text('Bilgileri kontrol et'), findsOneWidget);
  });

  testWidgets('hiçbir şey bulunamazsa form değişmez', (tester) async {
    await _pumpScanForm(
      tester,
      recognizer: (_) async => 'Okunamayan anlamsız metin',
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Kira');
    await _scanFromGallery(tester);

    expect(
      _fieldText(tester, find.widgetWithText(TextFormField, 'Ad')),
      'Kira',
    );
    expect(find.text('Faturada bilgi bulamadım'), findsOneWidget);
  });

  testWidgets('seçimden vazgeçilince hiçbir şey olmaz', (tester) async {
    var recognizerCalled = false;
    await _pumpScanForm(
      tester,
      picker: (_) async => null,
      recognizer: (_) async {
        recognizerCalled = true;
        return 'Netflix 229,99 TL';
      },
    );

    await _scanFromGallery(tester);

    expect(recognizerCalled, isFalse);
    expect(find.text('Bilgileri kontrol et'), findsNothing);
    expect(find.text('Faturada bilgi bulamadım'), findsNothing);
  });

  testWidgets('tanıyıcı hata atarsa çökmez ve buton yeniden kullanılır', (
    tester,
  ) async {
    var attempt = 0;
    await _pumpScanForm(
      tester,
      recognizer: (_) async {
        attempt++;
        if (attempt == 1) throw StateError('OCR hatası');
        return 'Spotify\nToplam: 59,99 TL';
      },
    );

    await _scanFromGallery(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Faturada bilgi bulamadım'), findsOneWidget);

    await _scanFromGallery(tester);
    expect(tester.takeException(), isNull);
    expect(
      _fieldText(tester, find.widgetWithText(TextFormField, 'Ad')),
      'Spotify',
    );
    expect(
      _fieldText(tester, find.byKey(const Key('amount-field'))),
      '59,99',
    );
    expect(find.text('Bilgileri kontrol et'), findsOneWidget);
  });
}
