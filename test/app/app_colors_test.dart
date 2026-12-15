import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/app_colors.dart';
import 'package:when_app/app/theme.dart';

void main() {
  test('urgencyFor eşikleri', () {
    expect(urgencyFor(0), Urgency.near);
    expect(urgencyFor(3), Urgency.near);
    expect(urgencyFor(4), Urgency.mid);
    expect(urgencyFor(7), Urgency.mid);
    expect(urgencyFor(8), Urgency.far);
  });

  test('her iki temada AppColors var ve gradyan 3 renkli', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final c = t.extension<AppColors>()!;
      expect(c.primaryGradient.colors, const [
        Color(0xFF1E1B4B),
        Color(0xFF4F46E5),
        Color(0xFF8B5CF6),
      ]);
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
