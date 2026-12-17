import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifications/data/notification_providers.dart';
import '../../security/data/biometric_auth_service.dart';
import '../data/settings_providers.dart';
import '../../../core/widgets/app_card.dart';

import 'package:material_ui/material_ui.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(reminderDaysProvider);
    final monthlySummary = ref.watch(monthlySummaryNotificationProvider);
    final themeMode = ref.watch(themeModeProvider);
    final logoLookup = ref.watch(logoLookupProvider);
    final biometricLock = ref.watch(biometricLockProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('Bildirimler'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Hatırlatma zamanı', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Ödeme gününden ne kadar önce, sabah 09:00\'da bildirim gelsin.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SegmentedButton<int>(
                  segments: [
                    for (final d in ReminderDaysNotifier.options)
                      ButtonSegment(value: d, label: Text(_label(d))),
                  ],
                  selected: {days},
                  onSelectionChanged: (selection) {
                    ref
                        .read(reminderDaysProvider.notifier)
                        .set(selection.first);
                  },
                ),
                const SizedBox(height: 12),
                const Divider(),
                SwitchListTile(
                  key: const Key('monthly-summary-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aylık özet bildirimi'),
                  subtitle: const Text(
                    'Her ayın 1\'inde sabah 09:00\'da o ayki ödeme özetini gönder',
                  ),
                  value: monthlySummary,
                  onChanged: (v) async {
                    await ref
                        .read(monthlySummaryNotificationProvider.notifier)
                        .set(v);
                    if (v) {
                      await ref
                          .read(notificationServiceProvider)
                          .requestPermission()
                          .catchError((_) => false);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Görünüm'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Tema', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SegmentedButton<ThemeMode>(
                  key: const Key('theme-mode-selector'),
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistem'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Açık'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Koyu'),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    ref.read(themeModeProvider.notifier).set(selection.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Logolar'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('İnternetten logo bul'),
              subtitle: const Text(
                'Listede olmayan servislerin logosu internetten indirilir',
              ),
              value: logoLookup == true,
              onChanged: (v) => ref.read(logoLookupProvider.notifier).set(v),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Güvenlik'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile(
              key: const Key('biometric-lock-switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Biyometrik kilit'),
              subtitle: const Text(
                'Uygulamayı parmak izi, yüz tanıma veya ekran kilidiyle koru',
              ),
              value: biometricLock,
              onChanged: (v) => _toggleBiometricLock(context, ref, v),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 24),
            _SectionTitle('Geliştirici'),
            AppCard(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Test bildirimi gönder'),
                onPressed: () async {
                  final service = ref.read(notificationServiceProvider);
                  await service.requestPermission();
                  await service.sendTest();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _label(int days) => days == 0 ? 'Aynı gün' : '$days gün';

  static Future<void> _toggleBiometricLock(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    final auth = ref.read(biometricAuthServiceProvider);
    if (enable) {
      final supported = await auth.isAvailable();
      if (!supported) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'Bu cihazda biyometrik kilit veya ekran kilidi bulunamadı.',
                ),
              ),
            );
        }
        return;
      }
    }
    ref.read(biometricPromptActiveProvider.notifier).set(true);
    final bool verified;
    try {
      verified = await auth.authenticate(
        reason: enable
            ? 'Biyometrik kilidi açmak için doğrula'
            : 'Biyometrik kilidi kapatmak için doğrula',
      );
    } finally {
      ref.read(biometricPromptActiveProvider.notifier).set(false);
    }
    if (verified) {
      await ref.read(biometricLockProvider.notifier).set(enable);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
