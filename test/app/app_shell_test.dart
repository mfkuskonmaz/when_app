import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:when_app/app/app_nav_bar.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('alt menüde dört sekme var ve Ayarlar açılır', (tester) async {
    await pumpApp(tester);
    for (final l in ['Ana sayfa', 'Takvim', 'Özet', 'Ayarlar']) {
      expect(
        find.descendant(
          of: find.byType(AppNavBar),
          matching: find.text(l),
        ),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Hatırlatma zamanı'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('ana sayfanın üst çubuğunda takvim/özet/ayar ikonu yok',
      (tester) async {
    await pumpApp(tester);
    expect(find.byTooltip('Takvim'), findsNothing);
    expect(find.byTooltip('Özet'), findsNothing);
    expect(find.text('Merhaba 👋'), findsOneWidget);
  });
}
