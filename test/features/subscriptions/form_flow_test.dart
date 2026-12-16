import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/presentation/widgets/subscription_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('FAB yeni abonelik formunu açar', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Yeni abonelik'), findsOneWidget);
  });

  testWidgets('yeni abonelik formu açıkken alt menü görünmez', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('add-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Ayarlar').hitTestable(), findsNothing);
  });

  test('uygulama dikey yönde kilitlidir', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:screenOrientation="portrait"'));
  });

  testWidgets('kaydırma ilerledikçe çöp ikonu büyür', (tester) async {
    await pumpApp(tester, subs: [
      Subscription(
        id: 1,
        name: 'Netflix',
        amount: 10,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
      ),
    ]);
    final card = find.byType(SubscriptionCard);
    final gesture = await tester.startGesture(tester.getCenter(card));
    double scale() => tester
        .widget<Transform>(find.byKey(const Key('delete-icon-scale')))
        .transform
        .storage[0]; // x ekseni ölçeği (z ekseni hep 1)

    // İlk hareket sürükleme eşiğini aşar; ölçüm sonraki hareketlerle yapılır.
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    final small = scale();
    await gesture.moveBy(const Offset(-150, 0));
    await tester.pump();
    final large = scale();

    expect(small, greaterThanOrEqualTo(0.6));
    expect(large, greaterThan(small));
    expect(large, lessThanOrEqualTo(1.25));
    await gesture.up();
    await tester.pumpAndSettle();
  });
}
