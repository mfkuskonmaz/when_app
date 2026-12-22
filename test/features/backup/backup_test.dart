import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/backup/data/backup_service.dart';
import 'package:when_app/features/backup/domain/backup_codec.dart';
import 'package:when_app/features/backup/domain/csv_export.dart';
import 'package:when_app/features/logos/data/icon_storage.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/l10n/l10n.dart';

import '../../helpers/pump_app.dart';

Subscription _sub(String name, {double amount = 100}) => Subscription(
      name: name,
      amount: amount,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 1, 31),
    );

typedef _Phone = ({
  SubscriptionRepository repo,
  BackupService service,
  Directory dir,
});

_Phone _phone() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final dir = Directory.systemTemp.createTempSync('backup_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  final repo = SubscriptionRepository(db, clock: () => DateTime(2026, 6, 1));
  return (
    repo: repo,
    service: BackupService(
      repo,
      IconStorage(() async => dir),
      () => DateTime(2026, 12, 23),
    ),
    dir: dir,
  );
}

class _FakeService implements BackupService {
  _FakeService(this.current);

  final List<Subscription> current;
  Backup? restored;

  @override
  Future<Uint8List> create() async => _bytes();

  @override
  Future<void> restore(Backup backup) async => restored = backup;

  @override
  Future<List<Subscription>> subscriptions() async => current;
}

Uint8List _bytes() => encodeBackup(
      Backup(
        createdAt: DateTime(2026, 12, 20),
        entries: [BackupEntry(subscription: _sub('Netflix'))],
      ),
    );

Uint8List _edited(void Function(Map<String, dynamic> json) edit) {
  final json = jsonDecode(utf8.decode(_bytes())) as Map<String, dynamic>;
  edit(json);
  return utf8.encode(jsonEncode(json));
}

void main() {
  setUpAll(initializeDateFormatting);
  tearDown(() => Intl.defaultLocale = null);

  test('yedek başka telefonda alanlar, geçmiş ve görselle geri gelir', () async {
    final a = _phone();
    final photo = File('${a.dir.path}/foto.jpg')..writeAsBytesSync([1, 2, 3]);
    final id = await a.repo.add(
      Subscription(
        name: 'Çığ "TV"; ğ',
        amount: 99.9,
        currency: 'GBP',
        period: BillingPeriod.yearly,
        startDate: DateTime(2026, 1, 31),
        category: 'Müzik',
        isActive: false,
        trialEndDate: DateTime(2026, 2, 28),
        website: 'ornek.com',
        iconPath: photo.path,
        iconSource: IconSource.gallery,
      ),
    );
    final saved = (await a.repo.watchAll().first).single;
    await a.repo.update(saved.copyWith(amount: 120));
    await a.repo.add(
      _sub('Elektrik', amount: 0).copyWith(isVariableAmount: true),
    );
    expect(id, isPositive);
    final bytes = await a.service.create();

    final b = _phone();
    // Yeni telefondaki kayıtlar kimlikleri kaydırır.
    final oldIcon = File('${b.dir.path}/eski.png')..writeAsBytesSync([9]);
    for (final n in ['X', 'Y', 'Z']) {
      await b.repo.add(
        _sub(n).copyWith(
          iconPath: oldIcon.path,
          iconSource: IconSource.gallery,
        ),
      );
    }
    await b.service.restore(decodeBackup(bytes));

    final list = await b.repo.watchAll().first;
    expect(list, hasLength(2));
    final tv = list.firstWhere((s) => s.currency == 'GBP');
    final expected = (await a.repo.watchAll().first)
        .firstWhere((s) => s.currency == 'GBP');
    Map<String, Object?> portable(Subscription s) =>
        s.toMap()..remove('id')..remove('iconPath');
    expect(portable(tv), portable(expected));
    expect(File(tv.iconPath!).readAsBytesSync(), [1, 2, 3]);
    expect(oldIcon.existsSync(), isFalse);

    final change = (await b.repo.watchPriceChanges().first).single;
    expect(change.subscriptionId, tv.id);
    expect((change.oldAmount, change.newAmount), (99.9, 120));
    expect(change.changedAt, DateTime(2026, 6, 1));
  });

  test('geri yükleme yarıda kalırsa eski kayıtlar korunur', () async {
    final p = _phone();
    await p.repo.add(_sub('Eski'));
    final broken = Backup(
      createdAt: DateTime(2026),
      entries: [
        BackupEntry(
          subscription: _sub('Yeni'),
          image: (bytes: Uint8List.fromList([1]), ext: 'png'),
        ),
        // Veritabanı 100 karakterden uzun adı reddeder.
        BackupEntry(subscription: _sub('a' * 101)),
      ],
    );
    await expectLater(p.service.restore(broken), throwsA(anything));
    expect((await p.repo.watchAll().first).single.name, 'Eski');
    expect(Directory('${p.dir.path}/icons').listSync(), isEmpty);
  });

  test('bozuk, yabancı ve kötü niyetli dosyalar reddedilir', () {
    void first(Map<String, dynamic> j, String key, Object? value) =>
        ((j['subscriptions'] as List).first as Map)[key] = value;
    final invalid = <Uint8List>[
      Uint8List(0),
      utf8.encode('merhaba'),
      utf8.encode('{}'),
      utf8.encode('[]'),
      Uint8List.fromList([0xFF, 0xFE, 0x00]),
      _edited((j) => j['app'] = 'Başka'),
      _edited((j) => j.remove('subscriptions')),
      _edited((j) => first(j, 'name', '  ')),
      _edited((j) => first(j, 'amount', -5)),
      _edited((j) => first(j, 'currency', 'XXX')),
      _edited((j) => first(j, 'period', 'daily')),
      _edited((j) => first(j, 'startDate', 'dün')),
      _edited((j) => first(j, 'image', {'ext': '../../x', 'data': 'AQ=='})),
    ];
    for (final bytes in invalid) {
      expect(
        () => decodeBackup(bytes),
        throwsA(
          isA<BackupException>()
              .having((e) => e.error, 'error', BackupError.invalid),
        ),
      );
    }
    expect(
      () => decodeBackup(_edited((j) => j['format'] = 2)),
      throwsA(
        isA<BackupException>()
            .having((e) => e.error, 'error', BackupError.newerVersion),
      ),
    );
  });

  test('CSV dile göre ayrılır, tırnak ve formüller güvenlidir', () {
    final subs = [_sub('A "B"', amount: 1234.5), _sub('=1+1')];
    Intl.defaultLocale = 'tr';
    final tr = utf8.decode(encodeCsv(subs, currentL10n)).split('\r\n');
    expect(encodeCsv(subs, currentL10n).take(3), [0xEF, 0xBB, 0xBF]);
    expect(tr[1], startsWith('"A ""B""";"1234,50";"TRY";"Aylık"'));
    expect(tr[2], startsWith('"\'=1+1"'));
    Intl.defaultLocale = 'en';
    final en = utf8.decode(encodeCsv(subs, currentL10n)).split('\r\n');
    expect(en[1], startsWith('"A ""B""","1234.50","TRY","Monthly"'));
  });

  group('Ayarlar', () {
    Future<void> open(WidgetTester tester, List overrides) async {
      tester.view.physicalSize = const Size(420, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, overrides: overrides);
      await tester.tap(find.text('Ayarlar'));
      await tester.pumpAndSettle();
    }

    Future<void> tapTile(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    testWidgets('yedek tarihli dosya adıyla kaydedilir', (tester) async {
      String? name;
      await open(tester, [
        backupServiceProvider.overrideWithValue(_FakeService(const [])),
        fileSaverProvider.overrideWithValue((n, bytes, type) async {
          name = n;
          return true;
        }),
      ]);
      await tapTile(tester, 'backup-tile');
      expect(name, matches(r'^whenapp-\d{4}-\d\d-\d\d\.json$'));
      expect(find.text('Yedek kaydedildi'), findsOneWidget);
    });

    testWidgets('geri yükleme silinecekleri söyler ve onaysız yapılmaz', (
      tester,
    ) async {
      final service = _FakeService([_sub('A'), _sub('B')]);
      await open(tester, [
        backupServiceProvider.overrideWithValue(service),
        backupPickerProvider.overrideWithValue(() async => _bytes()),
      ]);
      await tapTile(tester, 'restore-tile');
      expect(find.textContaining('kayıtlı 2 abonelik kalıcı'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(service.restored, isNull);

      await tapTile(tester, 'restore-tile');
      await tapTile(tester, 'restore-confirm');
      expect(service.restored!.entries.single.subscription.name, 'Netflix');
      expect(find.text('1 abonelik geri yüklendi'), findsOneWidget);
    });

    testWidgets('yanlış dosyada açıklama gösterilir', (tester) async {
      final service = _FakeService(const []);
      await open(tester, [
        backupServiceProvider.overrideWithValue(service),
        backupPickerProvider.overrideWithValue(() async => utf8.encode('x')),
      ]);
      await tapTile(tester, 'restore-tile');
      expect(find.textContaining('geçerli bir WhenApp yedeği'), findsOneWidget);
      expect(service.restored, isNull);
    });
  });
}
