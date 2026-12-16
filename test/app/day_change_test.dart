import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/time/today_provider.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('uygulama öne gelince gün değişimi kalan güne yansır',
      (tester) async {
    var now = DateTime(2026, 5, 10, 12);
    await pumpApp(
      tester,
      subs: [
        Subscription(
          id: 1,
          name: 'Netflix',
          amount: 10,
          period: BillingPeriod.monthly,
          startDate: DateTime(2026, 1, 12),
        ),
      ],
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    expect(find.text('2 gün kaldı'), findsOneWidget);

    now = DateTime(2026, 5, 11, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Yarın'), findsOneWidget);
  });
}
