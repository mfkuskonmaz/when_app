import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/features/notifications/data/notification_logo_renderer.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

Subscription _sub(String name, {String? iconPath}) => Subscription(
      id: 1,
      name: name,
      amount: 10,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 1, 1),
      iconPath: iconPath,
      iconSource: iconPath == null ? null : IconSource.gallery,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late NotificationLogoRenderer renderer;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('notif_logo');
    renderer = NotificationLogoRenderer(() async => temp);
  });
  tearDown(() => temp.delete(recursive: true));

  /// (x, y) noktasının 0xRRGGBBAA rengi.
  Future<int> pixel(String path, int x, int y) async {
    final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData();
    return data!.getUint32((y * image.width + x) * 4);
  }

  Future<int> whitePixels(String path) async {
    final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
    final data = await (await codec.getNextFrame()).image.toByteData();
    var count = 0;
    for (var i = 0; i < data!.lengthInBytes; i += 4) {
      if (data.getUint32(i) == 0xFFFFFFFF) count++;
    }
    return count;
  }

  test('durum çubuğu ikonu tanımlı, dosyası var ve küçültmede korunuyor', () {
    final android = NotificationService.details.android!;
    const res = 'android/app/src/main/res';

    expect(android.color, isNotNull);
    expect(android.largeIcon, isNull);
    for (final d in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      expect(File('$res/drawable-$d/${android.icon}.png').existsSync(), isTrue);
    }
    expect(
      File('$res/raw/keep.xml').readAsStringSync(),
      contains('@drawable/${android.icon}'),
    );
  });

  test('logo yolu bildirimin büyük ikonu olur', () {
    final icon = NotificationService.detailsFor('/x.png').android!.largeIcon;
    expect(icon, isA<FilePathAndroidBitmap>());
    expect(icon!.data, '/x.png');
  });

  test('marka logosu marka renginde zemine beyaz çizilir', () async {
    final path = (await renderer.render(_sub('Netflix')))!;
    expect(await pixel(path, 96, 8), 0xE50914FF);
    expect(await pixel(path, 0, 0), 0); // yuvarlak köşe saydam
    expect(await whitePixels(path), greaterThan(500));
  });

  test('galeri görseli markadan önce gelir', () async {
    final source = (await renderer.render(_sub('Kira')))!;
    final photo = await File(source).copy('${temp.path}/photo.png');
    final path = (await renderer.render(_sub('Netflix', iconPath: photo.path)))!;
    expect(await pixel(path, 96, 8), await pixel(source, 96, 8));
    expect(await pixel(path, 96, 8), isNot(0xE50914FF));
  });

  test('bozuk görselde baş harfe düşer', () async {
    final broken = File('${temp.path}/broken.png')..writeAsStringSync('x');
    final path = await renderer.render(_sub('Kira', iconPath: broken.path));
    expect(path, await renderer.render(_sub('Kira')));
    expect(await File(path!).exists(), isTrue);
  });

  test('kullanılmayan logolar silinir', () async {
    final netflix = (await renderer.render(_sub('Netflix')))!;
    final kira = (await renderer.render(_sub('Kira')))!;
    await renderer.deleteUnused({netflix});
    expect(File(netflix).existsSync(), isTrue);
    expect(File(kira).existsSync(), isFalse);
  });

  test('klasöre erişilemezse bildirim logosuz kalır', () async {
    final failing = NotificationLogoRenderer(() async => throw StateError('x'));
    expect(await failing.render(_sub('Netflix')), isNull);
  });
}
