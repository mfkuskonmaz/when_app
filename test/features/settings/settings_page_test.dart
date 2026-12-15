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
}
