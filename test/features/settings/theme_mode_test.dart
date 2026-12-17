import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('Ayarlar tema seçimini uygular ve kalıcı olarak kaydeder', (
    tester,
  ) async {
    await pumpApp(tester);

    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.system);

    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    final selector = find.byKey(const Key('theme-mode-selector'));
    await tester.scrollUntilVisible(selector, 200);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');

    await tester.tap(find.text('Açık'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.light);
    expect(prefs.getString('theme_mode'), 'light');

    await tester.tap(find.text('Sistem'));
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.system);
    expect(prefs.getString('theme_mode'), 'system');
  });
}
