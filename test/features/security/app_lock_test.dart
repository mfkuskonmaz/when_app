import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/features/security/data/biometric_auth_service.dart';

import '../../helpers/pump_app.dart';

class _StubBiometricAuth implements BiometricAuthService {
  _StubBiometricAuth({
    this.available = true,
    List<AuthOutcome>? results,
  }) : _results = List.of(results ?? const [AuthOutcome.success]);

  bool available;
  final List<AuthOutcome> _results;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<AuthOutcome> authenticate({required String reason}) async {
    calls++;
    if (_results.length > 1) return _results.removeAt(0);
    return _results.first;
  }
}

class _ThrowingAuth extends LocalAuthentication {
  _ThrowingAuth(this.code);

  final LocalAuthExceptionCode code;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) =>
      throw LocalAuthException(code: code);
}

void main() {
  testWidgets('kilit kapalıyken uygulama doğrudan açılır', (tester) async {
    final auth = _StubBiometricAuth();
    await pumpApp(tester, biometricLock: false, biometricAuth: auth);

    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(find.text('WhenApp'), findsOneWidget);
    expect(auth.calls, 0);
  });

  testWidgets('kilit açıkken açılışta doğrulanır ve içerik açılır', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [AuthOutcome.success]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);

    expect(auth.calls, 1);
    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(find.text('WhenApp'), findsOneWidget);
  });

  testWidgets('doğrulama başarısızsa kilit ekranı kalır, Kilidi aç ile açılır', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [AuthOutcome.canceled, AuthOutcome.success]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);

    expect(find.byKey(const Key('app-lock-screen')), findsOneWidget);
    expect(find.text('WhenApp kilitli'), findsOneWidget);
    expect(find.text('WhenApp').hitTestable(), findsNothing);

    await tester.tap(find.byKey(const Key('unlock-button')));
    await tester.pumpAndSettle();

    expect(auth.calls, 2);
    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
    expect(find.text('WhenApp'), findsOneWidget);
  });

  testWidgets('uygulama arka plana gidip dönünce yeniden kilitlenir', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [AuthOutcome.success, AuthOutcome.canceled, AuthOutcome.success]);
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
    final auth = _StubBiometricAuth(results: [AuthOutcome.canceled, AuthOutcome.success, AuthOutcome.success]);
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

  test('eklenti hataları doğru sonuca çevrilir', () async {
    Future<AuthOutcome> run(LocalAuthExceptionCode code) =>
        LocalBiometricAuthService(_ThrowingAuth(code)).authenticate(reason: 'x');

    expect(
      await run(LocalAuthExceptionCode.noCredentialsSet),
      AuthOutcome.notSetUp,
    );
    expect(
      await run(LocalAuthExceptionCode.userCanceled),
      AuthOutcome.canceled,
    );
    expect(
      await run(LocalAuthExceptionCode.biometricLockout),
      AuthOutcome.lockedOut,
    );
    expect(await run(LocalAuthExceptionCode.deviceError), AuthOutcome.failed);
  });

  testWidgets('telefonda kilit tanımlı değilse Ayarlar bunu söyler', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [AuthOutcome.notSetUp]);
    await pumpApp(tester, biometricAuth: auth);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    final tile = find.byKey(const Key('biometric-lock-switch'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    expect(find.textContaining('Önce telefonun ayarlarından'), findsOneWidget);
  });

  testWidgets('telefonun kilidi kaldırıldıysa uygulama dışarıda bırakmaz', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [AuthOutcome.notSetUp]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);
    expect(find.byKey(const Key('app-lock-screen')), findsNothing);
  });

  testWidgets('çok fazla hatalı denemede kilit ekranı nedenini yazar', (
    tester,
  ) async {
    final auth = _StubBiometricAuth(results: [AuthOutcome.lockedOut]);
    await pumpApp(tester, biometricLock: true, biometricAuth: auth);
    expect(find.byKey(const Key('app-lock-screen')), findsOneWidget);
    expect(find.textContaining('Çok fazla hatalı deneme'), findsOneWidget);
  });
}
