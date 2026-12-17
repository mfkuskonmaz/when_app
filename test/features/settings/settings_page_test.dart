import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('ayarlar anahtarı tercihi değiştirir', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    final tile = find.widgetWithText(SwitchListTile, 'İnternetten logo bul');
    await tester.scrollUntilVisible(tile, 200);
    await tester.pumpAndSettle();
    expect(tile, findsOneWidget);
    expect(
      find.text('Listede olmayan servislerin logosu internetten indirilir'),
      findsOneWidget,
    );
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('logo_lookup'), isTrue);
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(prefs.getBool('logo_lookup'), isFalse);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
  });

  testWidgets('aylık özet bildirimi anahtarı varsayılan açık gelir ve değişir', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    final tile = find.byKey(const Key('monthly-summary-switch'));
    expect(tile, findsOneWidget);
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('monthly_summary_notification'), isFalse);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(prefs.getBool('monthly_summary_notification'), isTrue);
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
  });
}
