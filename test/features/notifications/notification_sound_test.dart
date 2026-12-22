import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/notifications/notification_service.dart';

void main() {
  test('bildirim sesi tanımlı, dosyası var ve küçültmede korunuyor', () {
    final android = NotificationService.details.android!;
    final name = android.sound!.sound;
    const raw = 'android/app/src/main/res/raw';

    expect(android.playSound, isTrue);
    // Eski kanal sessizce varsayılan sesi çalmaya devam ederdi.
    expect(android.channelId, isNot('payment_reminders'));
    expect(File('$raw/$name.wav').existsSync(), isTrue);
    expect(File('$raw/keep.xml').readAsStringSync(), contains('@raw/$name'));
  });
}
