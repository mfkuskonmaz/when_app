import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../subscriptions/domain/subscription.dart';
import '../domain/avatar_source.dart';

/// Aboneliğin logosunu, fotoğrafını ya da baş harfini gösteren yuvarlak kare.
class SubscriptionAvatar extends StatelessWidget {
  const SubscriptionAvatar({
    super.key,
    required this.subscription,
    this.size = 44,
    this.heroTag,
  });

  final Subscription subscription;
  final double size;

  /// Verilirse görsel, listeden forma geçişte Hero ile uçar.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final source = resolveAvatar(subscription);
    final radius = BorderRadius.circular(size * 0.3);
    final initial = _initialBox(
      source is InitialAvatar ? source : initialAvatarFor(subscription.name),
    );

    final avatar = SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: radius,
        child: switch (source) {
          GalleryAvatar(:final path) ||
          DownloadedAvatar(:final path) => Image.file(
            File(path),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => initial,
          ),
          BrandAvatar(:final brand) => ColoredBox(
            color: brand.color,
            child: Center(
              child: SvgPicture.asset(
                brand.asset,
                width: size * 0.55,
                height: size * 0.55,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFFFFFFF),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          InitialAvatar() => initial,
        },
      ),
    );
    return heroTag == null ? avatar : Hero(tag: heroTag!, child: avatar);
  }

  Widget _initialBox(InitialAvatar source) {
    return ColoredBox(
      color: source.color,
      child: Center(
        child: Text(
          source.letter,
          style: TextStyle(
            color: const Color(0xFFFFFFFF),
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
