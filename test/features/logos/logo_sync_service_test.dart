import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/logos/data/icon_storage.dart';
import 'package:when_app/features/logos/data/logo_fetcher.dart';
import 'package:when_app/features/logos/data/logo_sync_service.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

class FakeFetcher implements LogoFetcher {
  final domains = <String>[];
  Set<String> failFor = {};
  int _running = 0;
  int maxConcurrent = 0;

  @override
  Future<Uint8List?> fetch(String domain) async {
    domains.add(domain);
    _running++;
    if (_running > maxConcurrent) maxConcurrent = _running;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    _running--;
    if (failFor.contains(domain)) return null;
    return Uint8List.fromList([1, 2, 3]);
  }
}

void main() {
  late AppDatabase db;
  late SubscriptionRepository repo;
  late FakeFetcher fetcher;
  late Directory dir;
  late LogoSyncService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SubscriptionRepository(db);
    fetcher = FakeFetcher();
    dir = Directory.systemTemp.createTempSync('logo_sync_test');
    service = LogoSyncService(
      fetcher: fetcher,
      storage: IconStorage(() async => dir),
      repo: repo,
    );
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Subscription sub(String name, {String? iconPath, String? website}) =>
      Subscription(
        name: name,
        amount: 10,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 1),
        iconPath: iconPath,
        website: website,
      );

  Future<List<Subscription>> seed(List<Subscription> subs) async {
    for (final s in subs) {
      await repo.add(s);
    }
    return repo.watchAll().first;
  }

  test('marka eşleşeni ve ikonu olanı atlar, eksikleri sırayla indirir',
      () async {
    final subs = await seed([
      sub('Netflix'),
      sub('Kendi1', iconPath: '/var/x.png'),
      sub('Kendi2'),
      sub('Kendi3'),
    ]);

    await service.syncMissing(subs);

    expect(fetcher.domains, ['kendi2.com', 'kendi3.com']);
    expect(fetcher.maxConcurrent, 1);
    final list = await repo.watchAll().first;
    final k2 = list.firstWhere((s) => s.name == 'Kendi2');
    expect(k2.iconSource, IconSource.downloaded);
    expect(File(k2.iconPath!).existsSync(), isTrue);
  });

  test('website varsa tahmin yerine o kullanılır', () async {
    final subs = await seed([sub('Kendi2', website: 'ornek.com.tr')]);

    await service.syncMissing(subs);

    expect(fetcher.domains, ['ornek.com.tr']);
  });

  test('hata/ağ yok: diğerleri işlenir, aynı oturumda tekrar denenmez',
      () async {
    fetcher.failFor = {'kendi2.com'};
    final subs = await seed([sub('Kendi2'), sub('Kendi3')]);

    await service.syncMissing(subs);
    await service.syncMissing(subs);

    expect(fetcher.domains.where((d) => d == 'kendi2.com').length, 1);
    expect(fetcher.domains, contains('kendi3.com'));
  });

  test('çalışan senkron varken ikinci çağrı hemen döner', () async {
    final subs = await seed([sub('Kendi2'), sub('Kendi3')]);

    final first = service.syncMissing(subs);
    await service.syncMissing(subs);
    await first;

    expect(fetcher.domains, ['kendi2.com', 'kendi3.com']);
    expect(fetcher.maxConcurrent, 1);
  });

  test('izin mid-sync kapanınca kalanlar indirilmez', () async {
    final subs = await seed([sub('Kendi2'), sub('Kendi3'), sub('Kendi4')]);

    await service.syncMissing(subs, isAllowed: () => fetcher.domains.isEmpty);

    expect(fetcher.domains, ['kendi2.com']);
  });

  test('senkron sırasında eklenen abonelik aynı çağrı bitmeden indirilir',
      () async {
    final first = await seed([sub('Kendi2')]);

    final running = service.syncMissing(first);
    await Future<void>.delayed(const Duration(milliseconds: 1));
    await repo.add(sub('Kendi3'));
    await service.syncMissing(await repo.watchAll().first);
    await running;

    expect(fetcher.domains, ['kendi2.com', 'kendi3.com']);
    expect(fetcher.maxConcurrent, 1);
  });

  test('indirilen logonun web sitesi değişince yeni alan adı çekilir', () async {
    final subs = await seed([sub('Kendi2', website: 'a.com')]);
    await service.syncMissing(subs);

    final saved = (await repo.watchAll().first).single;
    // Form böyle yapar: update ikon sütunlarına dokunmaz, ikon setIcon ile silinir.
    await repo.update(saved.copyWith(website: 'b.com'));
    await repo.setIcon(saved.id!, path: null, source: null);
    await service.syncMissing(await repo.watchAll().first);

    expect(fetcher.domains, ['a.com', 'b.com']);
  });

  test('başarısız olan abonelik web sitesi düzeltilince yeniden denenir',
      () async {
    fetcher.failFor = {'yanlis.com'};
    final subs = await seed([sub('Kendi2', website: 'yanlis.com')]);
    await service.syncMissing(subs);

    final saved = (await repo.watchAll().first).single;
    await repo.update(saved.copyWith(website: 'dogru.com'));
    await service.syncMissing(await repo.watchAll().first);

    expect(fetcher.domains, ['yanlis.com', 'dogru.com']);
  });

  test('indirme sürerken ikon atanırsa ezilmez, indirilen dosya silinir',
      () async {
    final subs = await seed([sub('Kendi2')]);
    final id = subs.single.id!;

    final running = service.syncMissing(subs);
    await Future<void>.delayed(const Duration(milliseconds: 1));
    // Form galeri fotoğrafını indirme bitmeden yazar.
    await repo.setIcon(id, path: '/galeri.jpg', source: IconSource.gallery);
    await running;

    final s = (await repo.watchAll().first).single;
    expect(fetcher.domains, ['kendi2.com']);
    expect(s.iconPath, '/galeri.jpg');
    expect(s.iconSource, IconSource.gallery);
    final icons = Directory('${dir.path}/icons');
    expect(icons.existsSync() ? icons.listSync() : const [], isEmpty);
  });
}
