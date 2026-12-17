import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/features/security/data/biometric_auth_service.dart';

import '../../helpers/pump_app.dart';

class _StubBiometricAuth implements BiometricAuthService {
  _StubBiometricAuth({
    this.available = true,
    List<bool>? results,
  }) : _results = List<bool>.from(results ?? const [true]);

  bool available;
  final List<bool> _results;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async {
    calls++;
    if (_results.length > 1) return _results.removeAt(0);
    return _results.first;
  }
}

void main() {
  testWidgets('kilit kapalıyken uygulama doğrudan açılır', (tester) async {
    final auth = _StubBiometricAuth();
    await pumpApp(tester, biometricLock: false, biometricAuth: auth);

    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(find.text('Merhaba 👋'), findsOneWidget);
    expect(auth.calls, 0);
  });

  testWidgets('kilit açıkken açılışta doğrulanır ve içerik açılır', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [true]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);

    expect(auth.calls, 1);
    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(find.text('Merhaba 👋'), findsOneWidget);
  });

  testWidgets('doğrulama başarısızsa kilit ekranı kalır, Kilidi aç ile açılır', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [false, true]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);

    expect(find.byKey(const Key('app-lock-screen')), findsOneWidget);
    expect(find.text('WhenApp kilitli'), findsOneWidget);
    expect(find.text('Merhaba 👋').hitTestable(), findsNothing);

    await tester.tap(find.byKey(const Key('unlock-button')));
    await tester.pumpAndSettle();

    expect(auth.calls, 2);
    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(find.text('Merhaba 👋'), findsOneWidget);
  });

  testWidgets('uygulama arka plana gidip dönünce yeniden kilitlenir', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [true, false, true]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);

    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(auth.calls, 1);

    // Arka plana gidip dönünce kilit tekrar devreye girer ve doğrulama ister.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(auth.calls, 2);
    expect(find.byKey(const Key('app-lock-screen')), findsOneWidget);

    await tester.tap(find.byKey(const Key('unlock-button')));
    await tester.pumpAndSettle();
    expect(auth.calls, 3);
    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
  });

  testWidgets('Ayarlar biyometrik kilidi doğrulama ile açar ve kapatır', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [false, true, true]);
    await pumpApp(tester, biometricAuth: auth);

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    final tile = find.byKey(const Key('biometric-lock-switch'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    // Doğrulama reddedilirse kapalı kalır.
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    // Doğrulama geçince açılır ve kalıcı kaydedilir.
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('biometric_lock'), isTrue);

    // Kapatırken de doğrulama ister ve kapatır.
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    expect(prefs.getBool('biometric_lock'), isFalse);
  });

  testWidgets('cihaz desteklemiyorsa uyarı gösterir ve anahtar kapalı kalır', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(available: false);
    await pumpApp(tester, biometricAuth: auth);

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    final tile = find.byKey(const Key('biometric-lock-switch'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    expect(
      find.text('Bu cihazda biyometrik kilit veya ekran kilidi bulunamadı.'),
      findsOneWidget,
    );
    expect(auth.calls, 0);
  });
}
