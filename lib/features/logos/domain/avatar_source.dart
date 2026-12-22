import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../subscriptions/domain/icon_source.dart';
import '../../subscriptions/domain/subscription.dart';
import 'brand_catalog.dart';

/// Bir aboneliğin görselinin nereden geleceği.
sealed class AvatarSource {
  const AvatarSource();
}

class GalleryAvatar extends AvatarSource {
  const GalleryAvatar(this.path);
  final String path;
}

class BrandAvatar extends AvatarSource {
  const BrandAvatar(this.brand);
  final Brand brand;
}

class DownloadedAvatar extends AvatarSource {
  const DownloadedAvatar(this.path);
  final String path;
}

class InitialAvatar extends AvatarSource {
  const InitialAvatar(this.letter, this.color);
  final String letter;
  final Color color;
}

const _palette = <Color>[
  Color(0xFF2563EB),
  Color(0xFF8B5CF6),
  Color(0xFF0EA5E9),
  Color(0xFF10B981),
  Color(0xFFF59E0B),
  Color(0xFFEF4444),
  Color(0xFFEC4899),
  Color(0xFF14B8A6),
];

bool _defaultExists(String path) => File(path).existsSync();

/// Öncelik: galeri → gömülü marka → indirilmiş logo → baş harf.
/// Dosyası diskte olmayan kaynak atlanır.
AvatarSource resolveAvatar(
  Subscription s, {
  bool Function(String path) fileExists = _defaultExists,
}) {
  final path = s.iconPath;
  final hasFile = path != null && fileExists(path);

  if (hasFile && s.iconSource == IconSource.gallery) {
    return GalleryAvatar(path);
  }
  final brand = matchBrand(s.name);
  if (brand != null) return BrandAvatar(brand);
  if (hasFile && s.iconSource == IconSource.downloaded) {
    return DownloadedAvatar(path);
  }
  return initialAvatarFor(s.name);
}

/// Ada göre baş harf ve sabit renk üretir.
InitialAvatar initialAvatarFor(String name) {
  final trimmed = name.trim();
  final letter = trimmed.isEmpty
      ? '?'
      : String.fromCharCode(trimmed.runes.first).toUpperCase();
  var hash = 0;
  for (final unit in trimmed.toLowerCase().codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return InitialAvatar(letter, _palette[hash % _palette.length]);
}
