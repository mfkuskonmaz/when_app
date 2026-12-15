import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../notifications/data/notification_providers.dart';
import '../data/settings_providers.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(reminderDaysProvider);
    final logoLookup = ref.watch(logoLookupProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
              ref.read(reminderDaysProvider.notifier).set(selection.first);
            },
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('İnternetten logo bul'),
            subtitle: const Text(
              'Listede olmayan servislerin logosu internetten indirilir',
            ),
            value: logoLookup == true,
            onChanged: (v) => ref.read(logoLookupProvider.notifier).set(v),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 32),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Test bildirimi gönder'),
              onPressed: () async {
                final service = ref.read(notificationServiceProvider);
                await service.requestPermission();
                await service.sendTest();
              },
            ),
          ],
        ],
      ),
    );
  }

  static String _label(int days) => days == 0 ? 'Aynı gün' : '$days gün';
}