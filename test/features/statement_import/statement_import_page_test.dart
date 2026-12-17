import 'dart:typed_data';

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
import 'package:when_app/features/statement_import/data/statement_providers.dart';
import 'package:when_app/features/statement_import/presentation/statement_import_page.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../../helpers/pump_app.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;
}

Future<SubscriptionRepository> _pumpImportPage(
  WidgetTester tester, {
  List<Subscription> existing = const [],
  Future<Uint8List?> Function()? picker,
  Future<String> Function(Uint8List bytes, {String? password})? extractor,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'logo_lookup': false});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final repo = SubscriptionRepository(db);

  if (existing.isNotEmpty) {
    await tester.runAsync(() async {
      for (final s in existing) {
        await repo.add(s);
      }
    });
  }

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('Ana sayfa')),
      ),
      GoRoute(
        path: '/statement-import',
        builder: (context, state) => const StatementImportPage(),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        subscriptionsProvider.overrideWith((ref) => Stream.value(existing)),
        notificationServiceProvider.overrideWithValue(
          _FakeNotificationService(),
        ),
        pdfFilePickerProvider.overrideWithValue(
          picker ?? () async => Uint8List.fromList([1, 2, 3]),
        ),
        pdfTextExtractorProvider.overrideWithValue(
          extractor ?? (_, {password}) async => '',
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
  router.push('/statement-import');
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tapSaveAndFinish(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.byKey(const Key('save-selected-button')));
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

  testWidgets('ana sayfadaki PDF düğmesi Ekstreden bul ekranını açar', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('import-statement-button')));
    await tester.pumpAndSettle();
    expect(find.text('Ekstreden bul'), findsOneWidget);
    expect(find.byKey(const Key('pick-pdf-button')), findsOneWidget);
  });

  testWidgets(
    'ekstreden bulunan yeni abonelikler seçili gelir ve yalnızca seçilenler eklenir',
    (tester) async {
      final repo = await _pumpImportPage(
        tester,
        existing: [
          Subscription(
            name: 'Netflix',
            amount: 229.99,
            period: BillingPeriod.monthly,
            startDate: DateTime(2026, 1, 15),
          ),
        ],
        extractor: (_, {password}) async => '''
15.12.2026  NETFLIX.COM ISTANBUL                 229,99
12.12.2026  SPOTIFY                              59,99
09.12.2026  IGDAS DOGALGAZ                       1.450,75 TL
''',
      );

      await tester.tap(find.byKey(const Key('pick-pdf-button')));
      await tester.pumpAndSettle();

      expect(find.text('3 abonelik bulundu'), findsOneWidget);
      expect(find.text('Zaten ekli'), findsOneWidget);
      expect(find.text('Tutar değişken'), findsOneWidget);
      expect(find.text('Seçilenleri ekle (2)'), findsOneWidget);

      await _tapSaveAndFinish(tester);

      expect(find.text('Ana sayfa'), findsOneWidget);
      final all = (await tester.runAsync(() => repo.watchAll().first))!;
      expect(all, hasLength(3));
      final byName = {for (final s in all) s.name: s};
      expect(byName['Spotify']!.amount, 59.99);
      expect(byName['İGDAŞ']!.isVariableAmount, isTrue);
      expect(byName['İGDAŞ']!.amount, 0);
    },
  );

  testWidgets('şifreli PDF için şifre sorar ve doğru şifreyle açar', (
    tester,
  ) async {
    await _pumpImportPage(
      tester,
      extractor: (_, {password}) async {
        if (password != '1995') throw const PdfPasswordRequiredException();
        return '12.12.2026  SPOTIFY  59,99 TL';
      },
    );

    await tester.tap(find.byKey(const Key('pick-pdf-button')));
    await tester.pumpAndSettle();

    expect(find.text('PDF şifre korumalı'), findsOneWidget);

    // Yanlış şifre tekrar ister.
    await tester.enterText(find.byKey(const Key('pdf-password-field')), '0000');
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    expect(find.text('Şifre hatalı. Tekrar dene.'), findsOneWidget);

    // Doğru şifre ekstreyi okur.
    await tester.enterText(find.byKey(const Key('pdf-password-field')), '1995');
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();

    expect(find.text('1 abonelik bulundu'), findsOneWidget);
    expect(find.text('Spotify'), findsOneWidget);
  });

  testWidgets('abonelik bulunamayan ekstrede boş durum gösterilir', (
    tester,
  ) async {
    await _pumpImportPage(
      tester,
      extractor: (_, {password}) async =>
          '14.12.2026  MIGROS TICARET A.S.  1.245,50',
    );

    await tester.tap(find.byKey(const Key('pick-pdf-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Ekstrede bilinen bir abonelik bulunamadı'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('retry-pdf-button')), findsOneWidget);
  });

  testWidgets('dosya seçiminden vazgeçilince giriş ekranı kalır', (
    tester,
  ) async {
    await _pumpImportPage(tester, picker: () async => null);

    await tester.tap(find.byKey(const Key('pick-pdf-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pick-pdf-button')), findsOneWidget);
    expect(find.text('Ekstrede bilinen bir abonelik bulunamadı'), findsNothing);
  });
}
