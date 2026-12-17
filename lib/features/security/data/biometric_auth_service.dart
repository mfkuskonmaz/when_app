import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Cihazın biyometrik (parmak izi / yüz tanıma) ya da ekran kilidiyle
/// doğrulama arayüzü. Testlerde sahte uygulamayla değiştirilir.
abstract class BiometricAuthService {
  Future<bool> isAvailable();
  Future<bool> authenticate({required String reason});
}

class LocalBiometricAuthService implements BiometricAuthService {
  LocalBiometricAuthService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported() || await _auth.canCheckBiometrics;
    } on PlatformException catch (error) {
      debugPrint('Biyometrik destek kontrol edilemedi: $error');
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on PlatformException catch (error) {
      debugPrint('Biyometrik doğrulama başarısız: $error');
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final biometricAuthServiceProvider = Provider<BiometricAuthService>(
  (ref) => LocalBiometricAuthService(),
);

/// Sistem biyometrik doğrulama penceresi açıkken true olur; böylece sistem
/// penceresinin tetiklediği kısa arka plan geçişleri ekranı yeniden kilitlemez.
class BiometricPromptActiveNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool active) => state = active;
}

final biometricPromptActiveProvider =
    NotifierProvider<BiometricPromptActiveNotifier, bool>(
  BiometricPromptActiveNotifier.new,
);
