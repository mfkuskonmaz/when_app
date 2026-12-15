import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/core/widgets/days_chip.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../../helpers/pump_app.dart';

Subscription sub({
  String name = 'X',
  double amount = 10,
  String currency = 'TRY',
  DateTime? start,
}) =>
    Subscription(
      id: name.hashCode,
      name: name,
      amount: amount,
      currency: currency,
      period: BillingPeriod.monthly,
      startDate: start ?? DateTime(2026, 1, 20),
    );

void main() {
  testWidgets('kart ve özet görünür, Divider yok', (tester) async {
    await pumpApp(tester, subs: [sub(name: 'Netflix'), sub(name: 'Spotify')]);
    expect(find.textContaining('2 aktif abonelik'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
    expect(find.byType(DaysChip), findsNWidgets(2));
  });

  testWidgets('iki para birimi ve uzun ad taşmaz', (tester) async {
    await pumpApp(tester, subs: [
      sub(name: 'Amazon Prime Video Kanallar Paketi Ultra', amount: 12345.67),
      sub(name: 'Dolar', amount: 9.99, currency: 'USD'),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text(formatMoney(9.99, 'USD')), findsWidgets);
  });
}
