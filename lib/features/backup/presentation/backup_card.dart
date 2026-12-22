import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/today_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../notifications/data/notification_providers.dart';
import '../data/backup_service.dart';
import '../domain/backup_codec.dart';
import '../domain/csv_export.dart';

/// Ayarlar'daki yedekleme, geri yükleme ve CSV satırları.
class BackupCard extends ConsumerStatefulWidget {
  const BackupCard({super.key});

  @override
  ConsumerState<BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends ConsumerState<BackupCard> {
  bool _busy = false;

  /// İşlem bitince gösterilecek metni döndürür; null ise sessiz biter.
  Future<void> _run(Future<String?> Function() action, String failure) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } on BackupException catch (error) {
      message = switch (error.error) {
        BackupError.invalid => currentL10n.restoreInvalid,
        BackupError.newerVersion => currentL10n.restoreNewer,
      };
    } catch (error) {
      debugPrint('Yedekleme hatası: $error');
      message = failure;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _fileName(String ext) {
    final day =
        DateFormat('yyyy-MM-dd', 'en').format(ref.read(clockProvider)());
    return 'whenapp-$day.$ext';
  }

  Future<String?> _backup() async {
    final bytes = await ref.read(backupServiceProvider).create();
    final saved = await ref.read(fileSaverProvider)(
      _fileName('json'),
      bytes,
      'application/json',
    );
    return saved ? currentL10n.backupSaved : null;
  }

  Future<String?> _exportCsv() async {
    final subs = await ref.read(backupServiceProvider).subscriptions();
    final saved = await ref.read(fileSaverProvider)(
      _fileName('csv'),
      encodeCsv(subs, currentL10n),
      'text/csv',
    );
    return saved ? currentL10n.csvSaved : null;
  }

  Future<String?> _restore() async {
    final service = ref.read(backupServiceProvider);
    final bytes = await ref.read(backupPickerProvider)();
    if (bytes == null) return null;
    final backup = decodeBackup(bytes);
    final existing = (await service.subscriptions()).length;
    if (!mounted) return null;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(l10n.restoreTitle),
          content: Text(
            [
              l10n.restoreFound(
                backup.entries.length,
                formatDate(backup.createdAt),
              ),
              if (existing > 0) l10n.restoreReplaces(existing),
            ].join('\n\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              key: const Key('restore-confirm'),
              style: existing > 0
                  ? TextButton.styleFrom(foregroundColor: scheme.error)
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.restoreAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return null;
    await service.restore(backup);
    // Yeni telefonda bildirim izni henüz istenmemiş olabilir.
    await ref
        .read(notificationServiceProvider)
        .requestPermission()
        .catchError((_) => false);
    return currentL10n.restoreDone(backup.entries.length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget tile(
      String key,
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
    ) =>
        ListTile(
          key: Key(key),
          contentPadding: EdgeInsets.zero,
          enabled: !_busy,
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          onTap: onTap,
        );

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          tile(
            'backup-tile',
            Icons.save_alt_rounded,
            l10n.backupAction,
            l10n.backupHint,
            () => _run(_backup, l10n.backupFailed),
          ),
          const Divider(),
          tile(
            'restore-tile',
            Icons.settings_backup_restore_rounded,
            l10n.restoreAction,
            l10n.restoreHint,
            () => _run(_restore, l10n.restoreFailed),
          ),
          const Divider(),
          tile(
            'csv-tile',
            Icons.table_chart_outlined,
            l10n.csvAction,
            l10n.csvHint,
            () => _run(_exportCsv, l10n.backupFailed),
          ),
        ],
      ),
    );
  }
}
