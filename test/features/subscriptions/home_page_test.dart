import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/core/widgets/days_chip.dart';
import 'package:when_app/core/widgets/staggered_entrance.dart';
import 'package:when_app/features/subscriptions/presentation/widgets/subscription_card.dart';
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

  testWidgets('aramada giriş animasyonu yeniden oynamaz', (tester) async {
    await pumpApp(tester, subs: [sub(name: 'Netflix'), sub(name: 'Spotify')]);
    await tester.enterText(find.byType(TextField).first, 'Net');
    await tester.pumpAndSettle();
    expect(find.text('Spotify'), findsNothing);
    // Arama temizlenince Spotify kartı yeniden oluşur; animasyon oynamamalı.
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();
    expect(find.text('Spotify'), findsOneWidget);
    final fades = tester.widgetList<FadeTransition>(find.descendant(
      of: find.byType(StaggeredEntrance),
      matching: find.byType(FadeTransition),
    ));
    for (final f in fades) {
      expect(f.opacity.value, 1.0);
    }
    expect(find.text('Netflix'), findsOneWidget);
  });

  testWidgets('kart gölgesi Material dışında, dış gölge olarak çizilir',
      (tester) async {
    await pumpApp(tester, subs: [sub(name: 'Netflix')]);
    final card = find.byType(SubscriptionCard);
    final shadowed = find.descendant(
      of: card,
      matching: find.byWidgetPredicate((w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          ((w.decoration as BoxDecoration).boxShadow?.isNotEmpty ?? false)),
    );
    expect(shadowed, findsOneWidget);
    expect(
      find.descendant(of: shadowed, matching: find.byType(InkWell)),
      findsWidgets,
    );
  });

  testWidgets('değişken kart Tutar değişken yazar, 0 göstermez', (tester) async {
    await pumpApp(tester, subs: [
      Subscription(
        id: 1,
        name: 'Elektrik',
        amount: 0,
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        category: 'Fatura',
        isVariableAmount: true,
      ),
    ]);
    expect(find.text('Tutar değişken'), findsOneWidget);
    expect(find.textContaining('0,00'), findsNothing);
    expect(find.byType(DaysChip), findsOneWidget);
  });
}
