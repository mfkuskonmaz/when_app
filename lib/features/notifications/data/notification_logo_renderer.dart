import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../logos/domain/avatar_source.dart';
import '../../logos/domain/brand_catalog.dart';
import '../../subscriptions/domain/subscription.dart';

/// Abonelik görselini bildirimde kullanılacak PNG dosyasına çizer.
///
/// Bildirim uygulama kapalıyken gösterildiği için Android'e hazır bir dosya
/// yolu verilmelidir. Görünüm `SubscriptionAvatar` ile aynıdır.
class NotificationLogoRenderer {
  NotificationLogoRenderer(this._baseDir);

  final Future<Directory> Function() _baseDir;

  static const _size = 192.0;
  static const _rect = Rect.fromLTWH(0, 0, _size, _size);
  static const _white = Color(0xFFFFFFFF);

  /// Dosya yolunu döndürür; daha önce çizildiyse yeniden çizmez.
  /// Çizilemezse null döner, bildirim logosuz gösterilir.
  Future<String?> render(Subscription s) async {
    try {
      final source = resolveAvatar(s);
      try {
        return await _renderSource(source);
      } catch (_) {
        // Bozuk görselde listedeki gibi baş harfe düşülür.
        if (source is InitialAvatar) rethrow;
        return await _renderSource(initialAvatarFor(s.name));
      }
    } catch (error) {
      debugPrint('Bildirim logosu çizilemedi: $error');
      return null;
    }
  }

  /// Artık hiçbir bildirimin kullanmadığı dosyaları siler.
  Future<void> deleteUnused(Set<String> used) async {
    try {
      final names = used.map(_fileName).toSet();
      final dir = await _directory();
      if (!await dir.exists()) return;
      await for (final file in dir.list()) {
        if (file is File && !names.contains(_fileName(file.path))) {
          await file.delete();
        }
      }
    } catch (error) {
      debugPrint('Eski bildirim logoları silinemedi: $error');
    }
  }

  Future<Directory> _directory() async =>
      Directory('${(await _baseDir()).path}/notification_logos');

  static String _fileName(String path) => path.split(RegExp(r'[/\\]')).last;

  // Kayıtlı görsellerin adı her değişiklikte yenilendiği için ad yeterlidir.
  static String _key(AvatarSource source) => switch (source) {
        BrandAvatar(:final brand) => 'brand_${brand.slug}',
        GalleryAvatar(:final path) ||
        DownloadedAvatar(:final path) =>
          'file_${_fileName(path)}',
        InitialAvatar(:final letter, :final color) =>
          'initial_${letter.runes.join('_')}_${color.toARGB32()}',
      };

  Future<String> _renderSource(AvatarSource source) async {
    final dir = await _directory();
    final file = File('${dir.path}/${_key(source)}.png');
    if (await file.exists()) return file.path;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, _rect)
      ..clipRRect(
        RRect.fromRectAndRadius(_rect, const Radius.circular(_size * 0.3)),
      );
    switch (source) {
      case BrandAvatar(:final brand):
        await _paintBrand(canvas, brand);
      case GalleryAvatar(:final path) || DownloadedAvatar(:final path):
        await _paintFile(canvas, path);
      case InitialAvatar():
        _paintInitial(canvas, source);
    }

    final picture = recorder.endRecording();
    final ui.Image image;
    try {
      image = await picture.toImage(_size.toInt(), _size.toInt());
    } finally {
      picture.dispose();
    }
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await dir.create(recursive: true);
      // Yarım kalan yazma geçerli dosya sanılmasın diye sonradan adlandırılır.
      final temp = File('${file.path}.tmp');
      await temp.writeAsBytes(data!.buffer.asUint8List(), flush: true);
      await temp.rename(file.path);
    } finally {
      image.dispose();
    }
    return file.path;
  }

  Future<void> _paintBrand(Canvas canvas, Brand brand) async {
    canvas.drawColor(brand.color, BlendMode.src);
    final info = await vg.loadPicture(SvgAssetLoader(brand.asset), null);
    final scale = _size * 0.55 / info.size.longestSide;
    canvas
      ..saveLayer(
        _rect,
        Paint()..colorFilter = const ColorFilter.mode(_white, BlendMode.srcIn),
      )
      ..translate(
        (_size - info.size.width * scale) / 2,
        (_size - info.size.height * scale) / 2,
      )
      ..scale(scale)
      ..drawPicture(info.picture)
      ..restore();
    info.picture.dispose();
  }

  Future<void> _paintFile(Canvas canvas, String path) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await File(path).readAsBytes(),
    );
    // Galeri fotoğrafı büyük olabilir; gereken boyutta çözülür.
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) => width < height
          ? ui.TargetImageSize(width: _size.toInt())
          : ui.TargetImageSize(height: _size.toInt()),
    );
    final image = (await codec.getNextFrame()).image;
    // Saydam logolar koyu bildirimde kaybolmasın diye beyaz zemine çizilir.
    canvas.drawColor(_white, BlendMode.src);
    paintImage(canvas: canvas, rect: _rect, image: image, fit: BoxFit.cover);
    image.dispose();
    codec.dispose();
  }

  void _paintInitial(Canvas canvas, InitialAvatar source) {
    canvas.drawColor(source.color, BlendMode.src);
    final text = TextPainter(
      text: TextSpan(
        text: source.letter,
        style: const TextStyle(
          color: _white,
          fontFamily: 'PlusJakartaSans',
          fontSize: _size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset((_size - text.width) / 2, (_size - text.height) / 2),
    );
    text.dispose();
  }
}
