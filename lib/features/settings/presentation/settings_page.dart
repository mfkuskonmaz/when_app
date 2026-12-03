import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/settings_providers.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(reminderDaysProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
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
        ],
      ),
    );
  }

  static String _label(int days) => days == 0 ? 'Aynı gün' : '$days gün';
}