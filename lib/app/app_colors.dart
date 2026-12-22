import 'package:material_ui/material_ui.dart';

enum Urgency { near, mid, far }

Urgency urgencyFor(int daysLeft) {
  if (daysLeft <= 3) return Urgency.near;
  if (daysLeft <= 7) return Urgency.mid;
  return Urgency.far;
}

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.surfaceCard,
    required this.border,
    required this.positive,
    required this.cardShadow,
    required Map<Urgency, Color> urgencyBgs,
    required Map<Urgency, Color> urgencyFgs,
  })  : _bgs = urgencyBgs,
        _fgs = urgencyFgs;

  final Color surfaceCard;

  /// Alan ve kart içi ayraç çizgisi.
  final Color border;

  /// Yalnızca olumlu durumlar (fiyat düşüşü gibi) için yeşil.
  final Color positive;
  final List<BoxShadow> cardShadow;
  final Map<Urgency, Color> _bgs;
  final Map<Urgency, Color> _fgs;

  Color urgencyBg(Urgency u) => _bgs[u]!;
  Color urgencyFg(Urgency u) => _fgs[u]!;

  static const light = AppColors(
    surfaceCard: Colors.white,
    border: Color(0xFFD8DFEA),
    positive: Color(0xFF047857),
    cardShadow: [
      BoxShadow(
        color: Color(0x0F0F172A),
        blurRadius: 10,
        offset: Offset(0, 2),
      ),
    ],
    urgencyBgs: {
      Urgency.near: Color(0xFFFEE2E2),
      Urgency.mid: Color(0xFFFFEDD5),
      Urgency.far: Color(0xFFE8EDF5),
    },
    urgencyFgs: {
      Urgency.near: Color(0xFFB91C1C),
      Urgency.mid: Color(0xFF9A3412),
      Urgency.far: Color(0xFF475569),
    },
  );

  static const dark = AppColors(
    surfaceCard: Color(0xFF192134),
    border: Color(0xFF334155),
    positive: Color(0xFF6EE7B7),
    cardShadow: [],
    urgencyBgs: {
      Urgency.near: Color(0xFF4C1D24),
      Urgency.mid: Color(0xFF47291A),
      Urgency.far: Color(0xFF2A3650),
    },
    urgencyFgs: {
      Urgency.near: Color(0xFFFCA5A5),
      Urgency.mid: Color(0xFFFDBA74),
      Urgency.far: Color(0xFFCBD5E1),
    },
  );

  @override
  AppColors copyWith({
    Color? surfaceCard,
    Color? border,
    Color? positive,
    List<BoxShadow>? cardShadow,
    Map<Urgency, Color>? urgencyBgs,
    Map<Urgency, Color>? urgencyFgs,
  }) =>
      AppColors(
        surfaceCard: surfaceCard ?? this.surfaceCard,
        border: border ?? this.border,
        positive: positive ?? this.positive,
        cardShadow: cardShadow ?? this.cardShadow,
        urgencyBgs: urgencyBgs ?? _bgs,
        urgencyFgs: urgencyFgs ?? _fgs,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Map<Urgency, Color> mix(Map<Urgency, Color> a, Map<Urgency, Color> b) => {
          for (final u in Urgency.values) u: Color.lerp(a[u], b[u], t)!,
        };
    return AppColors(
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      border: Color.lerp(border, other.border, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
      urgencyBgs: mix(_bgs, other._bgs),
      urgencyFgs: mix(_fgs, other._fgs),
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
