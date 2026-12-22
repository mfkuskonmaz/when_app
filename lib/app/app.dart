import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/time/today_provider.dart';
import '../features/logos/data/logo_providers.dart';
import '../features/notifications/data/notification_providers.dart';
import '../features/security/presentation/app_lock_gate.dart';
import '../features/currency/data/currency_providers.dart';
import '../features/settings/data/language_providers.dart';
import '../features/settings/data/settings_providers.dart';
import '../l10n/l10n.dart';
import 'router.dart';
import 'theme.dart';

class WhenApp extends ConsumerStatefulWidget {
  const WhenApp({super.key});

  @override
  ConsumerState<WhenApp> createState() => _WhenAppState();
}

class _WhenAppState extends ConsumerState<WhenApp>
    with WidgetsBindingObserver {
  // Uygulama arka planda gece yarısını geçerse "kaç gün kaldı" bilgileri
  // öne gelince yenilenir.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () {
      ref.read(todayProvider.notifier).refresh();
      ref.read(exchangeRatesProvider.notifier).refreshIfStale();
    },
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      ref.read(systemLocalesProvider.notifier).refresh(locales);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Bildirimler doğru dilde kurulsun diye dil önce belirlenir.
    final locale = ref.watch(appLocaleProvider);
    ref.watch(reminderSyncProvider);
    ref.watch(logoSyncProvider);

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'WhenApp',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(
          child: AppLockGate(child: child!),
        );
      },
    );
  }
}