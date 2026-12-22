import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifications/data/notification_providers.dart';
import '../../security/data/biometric_auth_service.dart';
import '../data/language_providers.dart';
import '../data/settings_providers.dart';
import 'language_sheet.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/choice_sheet.dart';
import '../../backup/presentation/backup_card.dart';
import '../../currency/data/currency_providers.dart';
import '../../currency/domain/exchange_rates.dart';
import '../../../core/widgets/section_title.dart';

import 'package:material_ui/material_ui.dart';
import '../../../l10n/l10n.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(reminderDaysProvider);
    final monthlySummary = ref.watch(monthlySummaryNotificationProvider);
    final themeMode = ref.watch(themeModeProvider);
    final logoLookup = ref.watch(logoLookupProvider);
    final biometricLock = ref.watch(biometricLockProvider);
    final totalCurrency = ref.watch(totalCurrencyProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navSettings),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(context.l10n.settingsNotifications),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.settingsReminder, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  context.l10n.settingsReminderHint,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final d in ReminderDaysNotifier.options)
                      ButtonSegment(value: d, label: Text(_label(context.l10n, d))),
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
                  title: Text(context.l10n.settingsMonthlySummary),
                  subtitle: Text(
                    context.l10n.settingsMonthlySummaryHint,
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
          SectionTitle(context.l10n.settingsAppearance),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.settingsTheme, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SegmentedButton<ThemeMode>(
                  key: const Key('theme-mode-selector'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(context.l10n.themeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(context.l10n.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(context.l10n.themeDark),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    ref.read(themeModeProvider.notifier).set(selection.first);
                  },
                ),
                const SizedBox(height: 16),
                const Divider(),
                ListTile(
                  key: const Key('language-tile'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.settingsLanguage),
                  subtitle: Text(
                    appLanguages[ref.watch(languageProvider)] ??
                        context.l10n.systemLanguage,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showLanguageSheet(context, ref),
                ),
                const Divider(),
                ListTile(
                  key: const Key('total-currency-tile'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.totalCurrency),
                  subtitle: Text(
                    '${totalCurrency ?? context.l10n.totalCurrencySeparate}\n'
                    '${context.l10n.totalCurrencyHint}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showChoiceSheet<String?>(
                    context,
                    title: (context) => context.l10n.totalCurrency,
                    options: (context) => {
                      null: context.l10n.totalCurrencySeparate,
                      for (final c in supportedCurrencies) c: c,
                    },
                    selected: totalCurrency,
                    onSelected: ref.read(totalCurrencyProvider.notifier).set,
                    keyOf: (c) => Key('total-currency-${c ?? 'separate'}'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(context.l10n.settingsLogos),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.settingsLogoLookup),
              subtitle: Text(
                context.l10n.settingsLogoLookupHint,
              ),
              value: logoLookup == true,
              onChanged: (v) => ref.read(logoLookupProvider.notifier).set(v),
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(context.l10n.settingsSecurity),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile(
              key: const Key('biometric-lock-switch'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.settingsBiometric),
              subtitle: Text(
                context.l10n.settingsBiometricHint,
              ),
              value: biometricLock,
              onChanged: (v) => _toggleBiometricLock(context, ref, v),
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(context.l10n.settingsData),
          const BackupCard(),
          if (kDebugMode) ...[
            const SizedBox(height: 24),
            SectionTitle(context.l10n.settingsDeveloper),
            AppCard(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(context.l10n.sendTestNotification),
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

  static String _label(AppLocalizations l10n, int days) =>
      days == 0 ? l10n.sameDay : l10n.daysShort(days);

  static Future<void> _toggleBiometricLock(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    final auth = ref.read(biometricAuthServiceProvider);
    void show(String message) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    if (enable && !await auth.isAvailable()) {
      show(currentL10n.biometricUnavailable);
      return;
    }
    ref.read(biometricPromptActiveProvider.notifier).set(true);
    final AuthOutcome outcome;
    try {
      outcome = await auth.authenticate(
        reason: enable
            ? currentL10n.biometricEnableReason
            : currentL10n.biometricDisableReason,
      );
    } finally {
      ref.read(biometricPromptActiveProvider.notifier).set(false);
    }
    switch (outcome) {
      case AuthOutcome.success:
        await ref.read(biometricLockProvider.notifier).set(enable);
      case AuthOutcome.notSetUp:
        // Telefonda kilit kalmadıysa ayar yine de kapatılabilsin.
        if (enable) {
          show(currentL10n.biometricNotSetUp);
        } else {
          await ref.read(biometricLockProvider.notifier).set(false);
        }
      case AuthOutcome.lockedOut:
        show(currentL10n.biometricLockedOut);
      case AuthOutcome.failed:
        show(currentL10n.biometricFailed);
      case AuthOutcome.canceled:
        break;
    }
  }
}
