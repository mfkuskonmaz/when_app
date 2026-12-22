import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../settings/data/settings_providers.dart';
import '../data/biometric_auth_service.dart';
import '../../../l10n/l10n.dart';

/// Biyometrik kilit açıkken uygulama içeriğini açılışta ve arka plandan
/// dönüşte koruyan katman.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  late bool _locked;
  bool _authenticating = false;
  bool _lockedOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _locked = ref.read(biometricLockProvider);
    if (_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _locked) _authenticate();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _handleBackground();
    } else if (state == AppLifecycleState.resumed) {
      _handleResume();
    }
  }

  void _handleBackground() {
    if (!ref.read(biometricLockProvider)) return;
    if (_authenticating || ref.read(biometricPromptActiveProvider)) return;
    if (!_locked) setState(() => _locked = true);
  }

  void _handleResume() {
    if (!ref.read(biometricLockProvider)) {
      if (_locked) setState(() => _locked = false);
      return;
    }
    if (_locked && !_authenticating && !ref.read(biometricPromptActiveProvider)) {
      _authenticate();
    }
  }

  Future<void> _authenticate() async {
    if (_authenticating || !mounted) return;
    _authenticating = true;
    ref.read(biometricPromptActiveProvider.notifier).set(true);
    try {
      final outcome = await ref
          .read(biometricAuthServiceProvider)
          .authenticate(reason: context.l10n.unlockReason);
      if (!mounted) return;
      setState(() {
        _lockedOut = outcome == AuthOutcome.lockedOut;
        // Telefonun ekran kilidi kaldırıldıysa doğrulanacak bir şey kalmaz;
        // kullanıcı kendi verisinin dışında kalmasın diye uygulama açılır.
        if (outcome == AuthOutcome.success || outcome == AuthOutcome.notSetUp) {
          _locked = false;
        }
      });
    } finally {
      _authenticating = false;
      if (mounted) {
        ref.read(biometricPromptActiveProvider.notifier).set(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockEnabled = ref.watch(biometricLockProvider);
    final showLock = lockEnabled && _locked;

    return Stack(
      children: [
        Offstage(offstage: showLock, child: widget.child),
        if (showLock) _LockScreen(onUnlock: _authenticate, lockedOut: _lockedOut),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock, required this.lockedOut});

  final bool lockedOut;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      key: const Key('app-lock-screen'),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Icon(
                      Icons.lock_outline,
                      size: 40,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(context.l10n.lockedTitle, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  lockedOut
                      ? context.l10n.biometricLockedOut
                      : context.l10n.lockedBody,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  key: const Key('unlock-button'),
                  label: context.l10n.unlock,
                  onPressed: onUnlock,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
