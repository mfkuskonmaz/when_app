import 'package:material_ui/material_ui.dart';

enum Urgency { near, mid, far }

Urgency urgencyFor(int daysLeft) {
  if (daysLeft <= 3) return Urgency.near;
  if (daysLeft <= 7) return Urgency.mid;
  return Urgency.far;
}

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primaryGradient,
    required this.surfaceCard,
    required this.cardShadow,
    required Map<Urgency, Color> urgencyBgs,
    required Map<Urgency, Color> urgencyFgs,
  })  : _bgs = urgencyBgs,
        _fgs = urgencyFgs;

  final LinearGradient primaryGradient;
  final Color surfaceCard;
  final List<BoxShadow> cardShadow;
  final Map<Urgency, Color> _bgs;
  final Map<Urgency, Color> _fgs;

  Color urgencyBg(Urgency u) => _bgs[u]!;
  Color urgencyFg(Urgency u) => _fgs[u]!;

  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF8B5CF6)],
  );

  static const light = AppColors(
    primaryGradient: _gradient,
    surfaceCard: Colors.white,
    cardShadow: [
      BoxShadow(
        color: Color(0x141E1B4B),
        blurRadius: 16,
        offset: Offset(0, 6),
      ),
    ],
    urgencyBgs: {
      Urgency.near: Color(0xFFFFE4E6),
      Urgency.mid: Color(0xFFFFEDD5),
      Urgency.far: Color(0xFFEEF2FF),
    },
    urgencyFgs: {
      Urgency.near: Color(0xFFE11D48),
      Urgency.mid: Color(0xFFC2410C),
      Urgency.far: Color(0xFF4F46E5),
    },
  );

  static const dark = AppColors(
    primaryGradient: _gradient,
    surfaceCard: Color(0xFF1A1740),
    cardShadow: [],
    urgencyBgs: {
      Urgency.near: Color(0x33E11D48),
      Urgency.mid: Color(0x33C2410C),
      Urgency.far: Color(0x334F46E5),
    },
    urgencyFgs: {
      Urgency.near: Color(0xFFFDA4AF),
      Urgency.mid: Color(0xFFFDBA74),
      Urgency.far: Color(0xFFA5B4FC),
    },
  );

  @override
  AppColors copyWith({
    LinearGradient? primaryGradient,
    Color? surfaceCard,
    List<BoxShadow>? cardShadow,
    Map<Urgency, Color>? urgencyBgs,
    Map<Urgency, Color>? urgencyFgs,
  }) =>
      AppColors(
        primaryGradient: primaryGradient ?? this.primaryGradient,
        surfaceCard: surfaceCard ?? this.surfaceCard,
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
      primaryGradient:
          LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
      urgencyBgs: mix(_bgs, other._bgs),
      urgencyFgs: mix(_fgs, other._fgs),
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
