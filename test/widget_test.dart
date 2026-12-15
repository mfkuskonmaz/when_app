import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('abonelik yoksa boş durum gösterilir', (tester) async {
    await pumpApp(tester);

    expect(find.text('Merhaba 👋'), findsOneWidget);
    expect(find.text('Henüz abonelik yok'), findsOneWidget);
  });
}
