import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/utils/formatters.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('takvim butonu takvim ekranı açılır ve oklar ayı değiştirir', (tester) async {
    await pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Takvim'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bu gün ödeme yok'), findsOneWidget);

    final now = DateTime.now();
    final thisMonth = formatMonth(now);
    final nextMonth = formatMonth(DateTime(now.year, now.month + 1));

    // Ay adı hem takvim başlığında hem de toplam satırında görünür.
    await tester.tap(find.byTooltip('Sonraki ay'));
    await tester.pumpAndSettle();
    expect(find.text(nextMonth), findsNWidgets(2));

    await tester.tap(find.byTooltip('Önceki ay'));
    await tester.pumpAndSettle();
    expect(find.text(thisMonth), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
