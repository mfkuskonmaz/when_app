import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/app/theme.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/features/logos/data/icon_storage.dart';
import 'package:when_app/features/logos/data/image_picker_provider.dart';
import 'package:when_app/features/logos/data/logo_providers.dart';
import 'package:when_app/features/logos/presentation/subscription_avatar.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/presentation/subscription_form_page.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;
}

class _FailingCopyStorage extends IconStorage {
  _FailingCopyStorage(Directory dir) : super(() async => dir);

  @override
  Future<String> copyFile(int subId, String sourcePath) async =>
      throw const FileSystemException('kopyalanamadı');
}

class _FailingAddRepository extends SubscriptionRepository {
  _FailingAddRepository(super.db);

  @override
  Future<int> add(Subscription s) async => throw StateError('disk dolu');
}

class FormEnv {
  FormEnv(this.prefs, this.repo, this.iconDir, this.photo);

  final SharedPreferences prefs;
  final SubscriptionRepository repo;

  /// IconStorage'ın kök klasörü; dosyalar `icons/` altına kopyalanır.
  final Directory iconDir;

  /// Görsel seçicinin döndürdüğü dosya.
  final File photo;

  List<FileSystemEntity> get storedIcons {
    final icons = Directory('${iconDir.path}/icons');
    return icons.existsSync() ? icons.listSync() : const [];
  }
}

Directory _tempDir(String prefix) {
  final dir = Directory.systemTemp.createTempSync(prefix);
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

/// Formu yerel bir router ile açar. [existing] verilirse önce veritabanına
/// eklenir ve düzenleme modunda açılır.
Future<FormEnv> pumpForm(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Subscription? existing,
  IconStorage Function(Directory iconDir)? storage,
  bool failingAdd = false,
}) async {
  // Formun tamamı (kaydet düğmesi dahil) ekrana sığsın.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'language': 'tr', ...prefs});
  final sharedPrefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final repo = SubscriptionRepository(db);
  final iconDir = _tempDir('form_icons');
  final photo = File('${_tempDir('form_photo').path}/photo.jpg')
    ..writeAsBytesSync([1, 2, 3]);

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
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        databaseProvider.overrideWithValue(db),
        priceChangesProvider.overrideWith((ref) => Stream.value(const [])),
        if (failingAdd)
          subscriptionRepositoryProvider.overrideWithValue(
            _FailingAddRepository(db),
          ),
        iconStorageProvider.overrideWithValue(
          storage?.call(iconDir) ?? IconStorage(() async => iconDir),
        ),
        imagePickerProvider.overrideWithValue(() async => photo.path),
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
  return FormEnv(sharedPrefs, repo, iconDir, photo);
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

/// Gerçek dosya işlemleri sahte zamanda ilerlemediği için kayıt gerçek
/// zamanda yürütülür.
Future<void> _tapAndWait(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await _finishSave(tester);
}

/// Onay animasyonu sahte zamanda biter; ardından formu kapatan devam kodu
/// gerçek zamanda çalışır. İkisi sırayla ilerletilir.
Future<void> _finishSave(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

Future<Subscription> _single(WidgetTester tester, FormEnv env) async {
  return (await tester.runAsync(() async => env.repo.watchAll().first))!
      .single;
}

Future<void> _pickPhoto(WidgetTester tester) async {
  await tester.tap(find.byType(SubscriptionAvatar));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Galeriden seç'));
  await tester.pumpAndSettle();
  // Önizleme dosyayı okur (aç, oku, kapat). Her adım gerçek G/Ç bekler;
  // okuma bitmezse Windows geçici klasörü silemez.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

Subscription _sample({
  String name = 'Netflix',
  String? iconPath,
  IconSource? iconSource,
  String? website,
}) =>
    Subscription(
      name: name,
      amount: 10,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 1, 1),
      iconPath: iconPath,
      iconSource: iconSource,
      website: website,
    );

void main() {
  testWidgets('marka eşleşmeyen adda izin sorusu çıkar, Evet web sitesi alanını açar',
      (tester) async {
    final env = await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'Benim Servisim');
    await tester.tap(_field('Tutar')); // odak kaybı
    await tester.pumpAndSettle();
    expect(find.text('Logo bulunsun mu?'), findsOneWidget);
    await tester.tap(find.text('Evet'));
    await tester.pumpAndSettle();
    expect(env.prefs.getBool('logo_lookup'), isTrue);
    expect(_field('Web sitesi'), findsOneWidget);
    expect(find.text('benimservisim.com'), findsOneWidget);
  });

  testWidgets('Netflix yazınca soru çıkmaz', (tester) async {
    final env = await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'Netflix');
    await tester.tap(_field('Tutar'));
    await tester.pumpAndSettle();
    expect(find.text('Logo bulunsun mu?'), findsNothing);
    expect(env.prefs.getBool('logo_lookup'), isNull);
  });

  testWidgets('Hayır sonrası tekrar sorulmaz ve web sitesi alanı yok',
      (tester) async {
    final env = await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'Benim Servisim');
    await tester.tap(_field('Tutar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hayır'));
    await tester.pumpAndSettle();
    expect(env.prefs.getBool('logo_lookup'), isFalse);
    expect(_field('Web sitesi'), findsNothing);

    await tester.tap(_field('Ad'));
    await tester.enterText(_field('Ad'), 'Başka Servis');
    await tester.tap(_field('Tutar'));
    await tester.pumpAndSettle();
    expect(find.text('Logo bulunsun mu?'), findsNothing);
  });

  testWidgets('izin sorusu kayıtta da sorulur, cevaptan sonra kayıt sürer',
      (tester) async {
    final env = await pumpForm(tester);
    await tester.enterText(_field('Tutar'), '50');
    await tester.enterText(_field('Ad'), 'Benim Servisim'); // odak adda kalır
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Logo bulunsun mu?'), findsOneWidget);

    await _tapAndWait(tester, find.text('Hayır'));

    expect(find.text('Ana sayfa'), findsOneWidget);
    expect((await _single(tester, env)).name, 'Benim Servisim');
    expect(env.prefs.getBool('logo_lookup'), isFalse);
  });

  testWidgets('web sitesi kayıtta saklanır, elle değiştirilince ad onu ezmez',
      (tester) async {
    final env = await pumpForm(tester, prefs: {'logo_lookup': true});
    await tester.enterText(_field('Ad'), 'Benim Servisim');
    await tester.pump();
    expect(find.text('benimservisim.com'), findsOneWidget);

    await tester.enterText(_field('Web sitesi'), 'servisim.io');
    await tester.enterText(_field('Ad'), 'Benim Servisim Pro');
    await tester.enterText(_field('Tutar'), '50');
    await _tapAndWait(tester, find.text('Ekle'));

    expect((await _single(tester, env)).website, 'servisim.io');
  });

  testWidgets('adın tahmini olan web sitesi null saklanır',
      (tester) async {
    final env = await pumpForm(tester, prefs: {'logo_lookup': true});
    await tester.enterText(_field('Tutar'), '50');
    await tester.enterText(_field('Ad'), 'Benim Servisim');
    await _tapAndWait(tester, find.text('Ekle'));

    expect((await _single(tester, env)).website, isNull);
  });

  testWidgets('görsel kopyalanamazsa abonelik bir kez fotoğrafsız kaydedilir',
      (tester) async {
    final env = await pumpForm(
      tester,
      prefs: {'logo_lookup': false},
      storage: _FailingCopyStorage.new,
    );
    await _pickPhoto(tester);
    await tester.enterText(_field('Ad'), 'Benim Servisim');
    await tester.enterText(_field('Tutar'), '50');
    await _tapAndWait(tester, find.text('Ekle'));

    expect(find.text('Ana sayfa'), findsOneWidget);
    final s = await _single(tester, env); // tam olarak bir kayıt
    expect(s.iconPath, isNull);
    expect(s.iconSource, isNull);
  });

  testWidgets('galeriden seçilen görsel kayıtta gallery olarak saklanır',
      (tester) async {
    final env = await pumpForm(tester, prefs: {'logo_lookup': false});
    await _pickPhoto(tester);
    await tester.enterText(_field('Ad'), 'Benim Servisim');
    await tester.enterText(_field('Tutar'), '50');
    await _tapAndWait(tester, find.text('Ekle'));

    final s = await _single(tester, env);
    expect(s.iconSource, IconSource.gallery);
    expect(s.iconPath, isNotNull);
    expect(s.iconPath, isNot(env.photo.path));
    expect(File(s.iconPath!).existsSync(), isTrue);
  });

  testWidgets('görsel seçip vazgeçince dosya kopyalanmaz', (tester) async {
    final env = await pumpForm(tester, prefs: {'logo_lookup': false});
    await _pickPhoto(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Ana sayfa'), findsOneWidget);
    expect(env.storedIcons, isEmpty);
  });

  testWidgets('Fotoğrafı kaldır galeri fotoğrafını kayıtta siler', (tester) async {
    final old = File('${_tempDir('old_icon').path}/old.jpg')
      ..writeAsBytesSync([1]);
    final env = await pumpForm(
      tester,
      existing: _sample(iconPath: old.path, iconSource: IconSource.gallery),
    );
    await tester.tap(find.byType(SubscriptionAvatar));
    await tester.pumpAndSettle();
    expect(find.text('Fotoğrafı kaldır'), findsOneWidget);
    expect(find.text('Logoyu kullan'), findsNothing);
    await tester.tap(find.text('Fotoğrafı kaldır'));
    await tester.pumpAndSettle();
    expect(old.existsSync(), isTrue); // kayda kadar dosya kalır

    await _tapAndWait(tester, find.text('Kaydet'));

    final s = await _single(tester, env);
    expect(s.iconPath, isNull);
    expect(s.iconSource, isNull);
    expect(old.existsSync(), isFalse);
  });

  testWidgets('galeri fotoğrafı yokken yalnızca Galeriden seç görünür',
      (tester) async {
    await pumpForm(tester);
    await tester.tap(find.byType(SubscriptionAvatar));
    await tester.pumpAndSettle();
    expect(find.text('Galeriden seç'), findsOneWidget);
    expect(find.text('Fotoğrafı kaldır'), findsNothing);
  });

  testWidgets('indirilen logoda web sitesi değişince logo temizlenir',
      (tester) async {
    final old = File('${_tempDir('old_logo').path}/logo.png')
      ..writeAsBytesSync([1]);
    final env = await pumpForm(
      tester,
      prefs: {'logo_lookup': true},
      existing: _sample(
        name: 'Benim Servisim',
        iconPath: old.path,
        iconSource: IconSource.downloaded,
        website: 'eski.com',
      ),
    );
    expect(find.text('eski.com'), findsOneWidget);
    await tester.enterText(_field('Web sitesi'), 'yeni.com');
    await _tapAndWait(tester, find.text('Kaydet'));

    final s = await _single(tester, env);
    expect(s.website, 'yeni.com');
    expect(s.iconPath, isNull);
    expect(s.iconSource, isNull);
    expect(old.existsSync(), isFalse);
  });

  testWidgets('web sitesi boşaltılınca null saklanır', (tester) async {
    final env = await pumpForm(
      tester,
      prefs: {'logo_lookup': true},
      existing: _sample(name: 'Benim Servisim', website: 'eski.com'),
    );
    await tester.enterText(_field('Web sitesi'), '');
    await _tapAndWait(tester, find.text('Kaydet'));

    expect((await _single(tester, env)).website, isNull);
  });

  testWidgets('kaydedince onay işareti görünür, sonra form kapanır',
      (tester) async {
    await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'Netflix');
    await tester.enterText(_field('Tutar'), '229,99');
    await tester.runAsync(() async {
      await tester.tap(find.text('Ekle'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('success-check')), findsOneWidget);
    expect(find.text('Ana sayfa'), findsNothing);

    await _finishSave(tester);
    expect(find.byKey(const Key('success-check')), findsNothing);
    expect(find.text('Ana sayfa'), findsOneWidget);
  });

  testWidgets('Ekle düğmesine üst üste basılınca tek kayıt oluşur',
      (tester) async {
    final env = await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'Netflix');
    await tester.enterText(_field('Tutar'), '50');
    await tester.runAsync(() async {
      await tester.tap(find.text('Ekle'));
      await tester.tap(find.text('Ekle'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await _finishSave(tester);

    final all = await tester.runAsync(() async => env.repo.watchAll().first);
    expect(all, hasLength(1));
  });

  testWidgets('NaN ve sonsuz tutar kabul edilmez', (tester) async {
    final env = await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'Netflix');
    for (final value in ['NaN', 'Infinity']) {
      await tester.enterText(_field('Tutar'), value);
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir tutar gir'), findsOneWidget);
    }
    final all = await tester.runAsync(() async => env.repo.watchAll().first);
    expect(all, isEmpty);
  });

  testWidgets('ad 100 karakterle sınırlıdır', (tester) async {
    await pumpForm(tester);
    await tester.enterText(_field('Ad'), 'a' * 150);
    await tester.pump();
    final field = tester.widget<EditableText>(
      find.descendant(of: _field('Ad'), matching: find.byType(EditableText)),
    );
    expect(field.controller.text.length, 100);
  });

  testWidgets('kayıt başarısız olursa hata gösterilir ve form açık kalır',
      (tester) async {
    await pumpForm(tester, failingAdd: true);
    await tester.enterText(_field('Ad'), 'Netflix');
    await tester.enterText(_field('Tutar'), '50');
    await _tapAndWait(tester, find.text('Ekle'));

    expect(find.text('Kaydedilemedi, tekrar dene.'), findsOneWidget);
    expect(find.text('Ana sayfa'), findsNothing);
    expect(find.byKey(const Key('success-check')), findsNothing);
  });

  testWidgets('yeni abonelik formunda Sil düğmesi yok', (tester) async {
    await pumpForm(tester);
    expect(find.byTooltip('Sil'), findsNothing);
  });

  testWidgets('düzenleme ekranındaki Sil onaydan sonra aboneliği ve görseli siler',
      (tester) async {
    final old = File('${_tempDir('old_icon').path}/old.jpg')
      ..writeAsBytesSync([1]);
    final env = await pumpForm(
      tester,
      existing: _sample(iconPath: old.path, iconSource: IconSource.gallery),
    );
    // Avatar dosyayı okuyor; okuma bitmeden Windows dosyayı silemez.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Abonelik silinsin mi?'), findsOneWidget);

    // Vazgeç hiçbir şey silmez.
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() async => env.repo.watchAll().first),
        hasLength(1));

    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, find.widgetWithText(FilledButton, 'Sil'));

    expect(find.text('Ana sayfa'), findsOneWidget);
    expect(await tester.runAsync(() async => env.repo.watchAll().first),
        isEmpty);
    expect(old.existsSync(), isFalse);
  });
}
