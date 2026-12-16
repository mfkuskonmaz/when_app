import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/utils/latest_only_queue.dart';

void main() {
  test('işler üst üste binmez, bekleyenlerden yalnızca sonuncusu çalışır',
      () async {
    final queue = LatestOnlyQueue();
    final log = <String>[];
    final gate = Completer<void>();

    final first = queue.run(() async {
      log.add('1 başladı');
      await gate.future;
      log.add('1 bitti');
    });
    final second = queue.run(() async => log.add('2'));
    final third = queue.run(() async => log.add('3'));

    await Future<void>.delayed(Duration.zero);
    expect(log, ['1 başladı'], reason: 'ilk iş bitmeden diğeri başlamaz');

    gate.complete();
    await Future.wait([first, second, third]);
    expect(log, ['1 başladı', '1 bitti', '3']);
  });

  test('hata veren iş kuyruğu durdurmaz', () async {
    final queue = LatestOnlyQueue();
    final log = <String>[];
    final failing = queue.run(() async => throw StateError('x'));
    final next = queue.run(() async => log.add('sonraki'));
    await expectLater(failing, throwsStateError);
    await next;
    expect(log, ['sonraki']);
  });
}
