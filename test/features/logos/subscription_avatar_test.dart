import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/logos/presentation/subscription_avatar.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

Subscription s0(String name) => Subscription(
  name: name,
  amount: 10,
  period: BillingPeriod.monthly,
  startDate: DateTime(2026, 1, 1),
);

Future<void> pump(WidgetTester t, String name) => t.pumpWidget(
  MaterialApp(
    home: Scaffold(body: SubscriptionAvatar(subscription: s0(name))),
  ),
);

void main() {
  testWidgets('Netflix için SVG logo çizer', (t) async {
    await pump(t, 'Netflix');
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  testWidgets('eşleşmeyen ad için baş harf çizer', (t) async {
    await pump(t, 'Kira');
    expect(find.text('K'), findsOneWidget);
    expect(find.byType(SvgPicture), findsNothing);
  });

  testWidgets('boş ad çökmez', (t) async {
    await pump(t, '  ');
    expect(find.text('?'), findsOneWidget);
  });
}
