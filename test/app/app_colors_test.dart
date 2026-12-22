import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/app_colors.dart';
import 'package:when_app/app/theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  test('urgencyFor eşikleri', () {
    expect(urgencyFor(0), Urgency.near);
    expect(urgencyFor(3), Urgency.near);
    expect(urgencyFor(4), Urgency.mid);
    expect(urgencyFor(7), Urgency.mid);
    expect(urgencyFor(8), Urgency.far);
  });

  test('her iki temada metin karşıtlığı en az 4.5', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final c = t.extension<AppColors>()!;
      final s = t.colorScheme;
      for (final bg in [t.scaffoldBackgroundColor, c.surfaceCard]) {
        for (final fg in [
          s.primary,
          s.onSurface,
          s.onSurfaceVariant,
          s.tertiary,
          s.error,
          c.positive,
        ]) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5),
              reason: '${t.brightness} $fg / $bg');
        }
      }
      for (final u in Urgency.values) {
        expect(_contrast(c.urgencyFg(u), c.urgencyBg(u)),
            greaterThanOrEqualTo(4.5), reason: '${t.brightness} $u');
      }
      expect(_contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
      expect(_contrast(s.onSecondaryContainer, s.secondaryContainer),
          greaterThanOrEqualTo(4.5));
    }
  });

  test('açık tema zemini açık, koyu tema zemini koyu', () {
    expect(
      AppTheme.light.scaffoldBackgroundColor.computeLuminance(),
      greaterThan(0.8),
    );
    expect(
      AppTheme.dark.scaffoldBackgroundColor.computeLuminance(),
      lessThan(0.1),
    );
  });
}
