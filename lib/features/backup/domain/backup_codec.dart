import 'dart:convert';
import 'dart:typed_data';

import '../../currency/domain/exchange_rates.dart';
import '../../subscriptions/domain/price_change.dart';
import '../../subscriptions/domain/subscription.dart';

enum BackupError {
  /// WhenApp yedeği değil ya da bozuk.
  invalid,

  /// Uygulamanın daha yeni bir sürümüyle alınmış.
  newerVersion,
}

class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}

typedef BackupImage = ({Uint8List bytes, String ext});

/// Yedekteki bir abonelik; görseli ve fiyat geçmişiyle birlikte.
/// [subscription] kimlik ve dosya yolu taşımaz, çünkü bunlar cihaza özeldir.
class BackupEntry {
  const BackupEntry({
    required this.subscription,
    this.image,
    this.changes = const [],
  });

  final Subscription subscription;
  final BackupImage? image;
  final List<PriceChange> changes;
}

class Backup {
  const Backup({required this.createdAt, required this.entries});

  final DateTime createdAt;
  final List<BackupEntry> entries;
}

const _app = 'WhenApp';
const _format = 1;
const backupImageTypes = {'png', 'jpg', 'jpeg', 'webp', 'gif', 'heic', 'ico'};

Uint8List encodeBackup(Backup backup) {
  final json = {
    'app': _app,
    'format': _format,
    'createdAt': backup.createdAt.toIso8601String(),
    'subscriptions': [
      for (final e in backup.entries)
        {
          ...e.subscription.toMap()
            ..remove('id')
            ..remove('iconPath'),
          if (e.image case final image?)
            'image': {'ext': image.ext, 'data': base64Encode(image.bytes)},
          'priceChanges': [
            for (final c in e.changes)
              {
                'oldAmount': c.oldAmount,
                'newAmount': c.newAmount,
                'currency': c.currency,
                'changedAt': c.changedAt.toIso8601String(),
              },
          ],
        },
    ],
  };
  return utf8.encode(const JsonEncoder.withIndent(' ').convert(json));
}

/// Dosyanın tamamını doğrular; tek bir kayıt bile bozuksa
/// [BackupException] atar, böylece yarım yedek geri yüklenmez.
Backup decodeBackup(Uint8List bytes) {
  try {
    final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    if (json['app'] != _app) throw const FormatException();
    final format = json['format'] as int;
    if (format > _format) {
      throw const BackupException(BackupError.newerVersion);
    }
    return Backup(
      createdAt: DateTime.parse(json['createdAt'] as String),
      entries: [
        for (final e in json['subscriptions'] as List)
          _entry(e as Map<String, dynamic>),
      ],
    );
  } on BackupException {
    rethrow;
  } catch (_) {
    // Tür, biçim ve enum hatalarının hepsi bozuk dosya demektir.
    throw const BackupException(BackupError.invalid);
  }
}

BackupEntry _entry(Map<String, dynamic> map) {
  final raw = Subscription.fromMap({...map, 'id': null, 'iconPath': null});
  _check(raw.name.trim().isNotEmpty && raw.name.length <= 100);
  _check(raw.category.isNotEmpty && raw.category.length <= 100);
  _check(supportedCurrencies.contains(raw.currency));
  _check(raw.amount.isFinite && raw.amount >= 0);
  _checkDate(raw.startDate);
  if (raw.trialEndDate case final trial?) _checkDate(trial);

  final image = _image(map['image'] as Map<String, dynamic>?);
  return BackupEntry(
    subscription: image == null ? raw.copyWith(clearIcon: true) : raw,
    image: image,
    changes: [
      for (final c in map['priceChanges'] as List? ?? const [])
        _change(c as Map<String, dynamic>),
    ],
  );
}

BackupImage? _image(Map<String, dynamic>? map) {
  if (map == null) return null;
  // Uzantı dosya adına girdiği için yalnızca bilinenler kabul edilir.
  final ext = (map['ext'] as String).toLowerCase();
  _check(backupImageTypes.contains(ext));
  return (bytes: base64Decode(map['data'] as String), ext: ext);
}

PriceChange _change(Map<String, dynamic> map) {
  final change = PriceChange(
    subscriptionId: 0, // geri yüklerken yeni kimlik verilir
    oldAmount: (map['oldAmount'] as num).toDouble(),
    newAmount: (map['newAmount'] as num).toDouble(),
    currency: map['currency'] as String,
    changedAt: DateTime.parse(map['changedAt'] as String),
  );
  _check(change.oldAmount.isFinite && change.oldAmount > 0);
  _check(change.newAmount.isFinite && change.newAmount > 0);
  _check(supportedCurrencies.contains(change.currency));
  return change;
}

void _check(bool ok) {
  if (!ok) throw const FormatException();
}

void _checkDate(DateTime d) => _check(d.year >= 1970 && d.year <= 2100);
