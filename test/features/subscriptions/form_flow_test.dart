import 'dart:io';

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
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/price_change.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/presentation/subscription_form_page.dart';
import 'package:when_app/features/subscriptions/presentation/widgets/subscription_card.dart';

import '../../helpers/pump_app.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;
}

Future<SubscriptionRepository> _pumpStandaloneForm(
  WidgetTester tester, {
  Subscription? existing,
  List<PriceChange> priceChanges = const [],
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
        priceChangesProvider.overrideWith((ref) => Stream.value(priceChanges)),
        notificationServiceProvider.overrideWithValue(
          _FakeNotificationService(),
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

Future<void> _tapSaveAndWait(WidgetTester tester, String label) async {
  await tester.runAsync(() async {
    await tester.tap(find.text(label));
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  for (var i = 0; i < 3; i++) {
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('FAB yeni abonelik formunu açar', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Yeni abonelik'), findsOneWidget);
  });

  testWidgets('yeni abonelik formu açıkken alt menü görünmez', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Ayarlar').hitTestable(), findsNothing);
  });

  test('uygulama dikey yönde kilitlidir', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:screenOrientation="portrait"'));
  });

  testWidgets('kaydırma ilerledikçe çöp ikonu büyür', (tester) async {
    await pumpApp(tester, subs: [
      Subscription(
        id: 1,
        name: 'Netflix',
        amount: 10,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
      ),
    ]);
    final card = find.byType(SubscriptionCard);
    final gesture = await tester.startGesture(tester.getCenter(card));
    double scale() => tester
        .widget<Transform>(find.byKey(const Key('delete-icon-scale')))
        .transform
        .storage[0]; // x ekseni ölçeği (z ekseni hep 1)

    // İlk hareket sürükleme eşiğini aşar; ölçüm sonraki hareketlerle yapılır.
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    final small = scale();
    await gesture.moveBy(const Offset(-150, 0));
    await tester.pump();
    final large = scale();

    expect(small, greaterThanOrEqualTo(0.6));
    expect(large, greaterThan(small));
    expect(large, lessThanOrEqualTo(1.25));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('anahtar açılınca tutar alanı gizlenir ve tutarsız kaydedilir', (
    tester,
  ) async {
    final repo = await _pumpStandaloneForm(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Elektrik');
    await tester.tap(find.byKey(const Key('variable-switch')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('amount-field')), findsNothing);
    await _tapSaveAndWait(tester, 'Ekle');

    final saved = (await tester.runAsync(() => repo.watchAll().first))!.single;
    expect(saved.name, 'Elektrik');
    expect(saved.isVariableAmount, isTrue);
    expect(saved.amount, 0);
  });

  testWidgets('değişken kayıt düzenlenirken anahtar açık gelir', (tester) async {
    await _pumpStandaloneForm(
      tester,
      existing: Subscription(
        name: 'Elektrik',
        amount: 0,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        category: 'Fatura',
        isVariableAmount: true,
      ),
    );
    final tile = tester.widget<SwitchListTile>(
      find.byKey(const Key('variable-switch')),
    );
    expect(tile.value, isTrue);
    expect(find.byKey(const Key('amount-field')), findsNothing);
  });

  testWidgets('değişken kayıtta anahtar kapatılınca tutar boş gelir ve tutar istenir', (
    tester,
  ) async {
    await _pumpStandaloneForm(
      tester,
      existing: Subscription(
        name: 'Elektrik',
        amount: 0,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        category: 'Fatura',
        isVariableAmount: true,
      ),
    );
    await tester.tap(find.byKey(const Key('variable-switch')));
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('amount-field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '');

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Geçerli bir tutar gir'), findsOneWidget);
  });

  testWidgets('düzenlemede tutar değişince fiyat geçmişine yazılır', (
    tester,
  ) async {
    final repo = await _pumpStandaloneForm(
      tester,
      existing: Subscription(
        name: 'Spotify',
        amount: 100,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        category: 'Müzik',
      ),
    );
    await tester.enterText(find.byKey(const Key('amount-field')), '140');
    await _tapSaveAndWait(tester, 'Kaydet');

    final changes = (await tester.runAsync(() => repo.watchPriceChanges().first))!;
    expect(changes, hasLength(1));
    expect(changes.single.oldAmount, 100);
    expect(changes.single.newAmount, 140);
  });

  testWidgets('düzenleme ekranı fiyat geçmişini listeler, yeni kayıtta görünmez', (
    tester,
  ) async {
    await _pumpStandaloneForm(
      tester,
      existing: Subscription(
        name: 'Spotify',
        amount: 140,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
      ),
      priceChanges: [
        PriceChange(
          subscriptionId: 1,
          oldAmount: 100,
          newAmount: 140,
          currency: 'TRY',
          changedAt: DateTime(2026, 6, 1),
        ),
      ],
    );
    expect(find.byKey(const Key('price-history')), findsOneWidget);
    expect(find.text('Fiyat geçmişi'), findsOneWidget);
    expect(find.text('↑ %40'), findsOneWidget);
  });
}
