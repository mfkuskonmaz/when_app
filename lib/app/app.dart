import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/time/today_provider.dart';
import '../features/logos/data/logo_providers.dart';
import '../features/notifications/data/notification_providers.dart';
import '../features/security/presentation/app_lock_gate.dart';
import '../features/settings/data/settings_providers.dart';
import 'router.dart';
import 'theme.dart';

class WhenApp extends ConsumerStatefulWidget {
  const WhenApp({super.key});

  @override
  ConsumerState<WhenApp> createState() => _WhenAppState();
}

class _WhenAppState extends ConsumerState<WhenApp> {
  // Uygulama arka planda gece yarısını geçerse "kaç gün kaldı" bilgileri
  // öne gelince yenilenir.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => ref.read(todayProvider.notifier).refresh(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reminderSyncProvider);
    ref.watch(logoSyncProvider);

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'WhenApp',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(
          child: AppLockGate(child: child!),
        );
      },
    );
  }
}