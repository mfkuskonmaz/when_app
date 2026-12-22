import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/today_provider.dart';
import '../../logos/data/icon_storage.dart';
import '../../logos/data/logo_providers.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/data/subscription_repository.dart';
import '../../subscriptions/domain/subscription.dart';
import '../domain/backup_codec.dart';

class BackupService {
  BackupService(this._repo, this._icons, this._clock);

  final SubscriptionRepository _repo;
  final IconStorage _icons;
  final DateTime Function() _clock;

  Future<Uint8List> create() async {
    final subs = await _repo.watchAll().first;
    final changes = await _repo.watchPriceChanges().first;
    return encodeBackup(
      Backup(
        createdAt: _clock(),
        entries: [
          for (final s in subs)
            BackupEntry(
              subscription: s,
              image: await _readImage(s.iconPath),
              changes: changes.where((c) => c.subscriptionId == s.id).toList(),
            ),
        ],
      ),
    );
  }

  /// Görsel okunamazsa yedek görselsiz sürer.
  Future<BackupImage?> _readImage(String? path) async {
    if (path == null) return null;
    try {
      final bytes = await File(path).readAsBytes();
      // Görsel içeriğinden tanındığı için bilinmeyen uzantı png sayılır.
      final ext = path.split('.').last.toLowerCase();
      return (bytes: bytes, ext: backupImageTypes.contains(ext) ? ext : 'png');
    } on FileSystemException catch (error) {
      debugPrint('Görsel yedeklenemedi: $error');
      return null;
    }
  }

  /// Kayıtlı abonelikleri siler ve yerine yedektekileri koyar. Hata olursa
  /// eski kayıtlar ve görselleri olduğu gibi kalır.
  Future<void> restore(Backup backup) async {
    final oldIcons = (await _repo.watchAll().first).map((s) => s.iconPath);
    final newIcons = <String>[];
    try {
      final items = <RestoredSubscription>[];
      for (final (i, e) in backup.entries.indexed) {
        var s = e.subscription;
        if (e.image case final image?) {
          final path = await _icons.saveBytes(i, image.bytes, ext: image.ext);
          newIcons.add(path);
          s = s.copyWith(iconPath: path);
        }
        items.add((subscription: s, changes: e.changes));
      }
      await _repo.replaceAll(items);
    } catch (_) {
      await _deleteIcons(newIcons);
      rethrow;
    }
    await _deleteIcons(oldIcons);
  }

  Future<void> _deleteIcons(Iterable<String?> paths) async {
    for (final path in paths) {
      try {
        await _icons.delete(path);
      } on FileSystemException catch (error) {
        debugPrint('Görsel silinemedi: $error');
      }
    }
  }

  Future<List<Subscription>> subscriptions() => _repo.watchAll().first;
}

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    ref.watch(subscriptionRepositoryProvider),
    ref.watch(iconStorageProvider),
    ref.watch(clockProvider),
  ),
);

/// Kullanıcının seçtiği yere dosya kaydeder; vazgeçilirse false.
typedef FileSaver = Future<bool> Function(
  String name,
  Uint8List bytes,
  String mimeType,
);

final fileSaverProvider = Provider<FileSaver>(
  (ref) => (name, bytes, mimeType) async {
    final uri = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: mimeType,
    );
    return uri != null;
  },
);

/// Yedek dosyası seçtirir; vazgeçilirse null. Bazı dosya yöneticileri JSON
/// türünü tanımadığı için tür süzülmez, içerik okunurken doğrulanır.
final backupPickerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return null;
    final file = files.single.xFile;
    if (await file.length() > _maxBackupBytes) {
      throw const BackupException(BackupError.invalid);
    }
    return file.readAsBytes();
  },
);

const _maxBackupBytes = 100 * 1024 * 1024;
