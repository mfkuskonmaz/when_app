import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../../../l10n/l10n.dart';

enum AuthOutcome {
  success,

  /// Kullanıcı vazgeçti ya da sistem pencereyi kapattı.
  canceled,

  /// Telefonda parmak izi, yüz veya ekran kilidi tanımlı değil.
  notSetUp,

  /// Çok fazla hatalı deneme yapıldı.
  lockedOut,
  failed,
}

AuthOutcome outcomeOf(LocalAuthExceptionCode code) => switch (code) {
      LocalAuthExceptionCode.userCanceled ||
      LocalAuthExceptionCode.systemCanceled ||
      LocalAuthExceptionCode.timeout ||
      LocalAuthExceptionCode.authInProgress =>
        AuthOutcome.canceled,
      LocalAuthExceptionCode.noCredentialsSet ||
      LocalAuthExceptionCode.noBiometricsEnrolled =>
        AuthOutcome.notSetUp,
      LocalAuthExceptionCode.temporaryLockout ||
      LocalAuthExceptionCode.biometricLockout =>
        AuthOutcome.lockedOut,
      _ => AuthOutcome.failed,
    };

/// Cihazın biyometrik (parmak izi / yüz tanıma) ya da ekran kilidiyle
/// doğrulama arayüzü. Testlerde sahte uygulamayla değiştirilir.
abstract class BiometricAuthService {
  Future<bool> isAvailable();
  Future<AuthOutcome> authenticate({required String reason});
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
  Future<AuthOutcome> authenticate({required String reason}) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Android'in varsayılan pencere metinleri yalnızca İngilizcedir.
        authMessages: [
          AndroidAuthMessages(
            signInTitle: 'WhenApp',
            signInHint: '',
            cancelButton: currentL10n.cancel,
          ),
        ],
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthOutcome.success : AuthOutcome.failed;
    } on LocalAuthException catch (error) {
      debugPrint('Biyometrik doğrulama başarısız: $error');
      return outcomeOf(error.code);
    } on PlatformException catch (error) {
      debugPrint('Biyometrik doğrulama başarısız: $error');
      return AuthOutcome.failed;
    } on MissingPluginException {
      return AuthOutcome.failed;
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
