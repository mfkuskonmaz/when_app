import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/price_change.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../../helpers/pump_app.dart';

Subscription _spotify({double amount = 140}) => Subscription(
      id: 1,
      name: 'Spotify',
      amount: amount,
      period: BillingPeriod.monthly,
      startDate: DateTime(2026, 1, 20),
      category: 'Müzik',
    );

PriceChange _recent(double from, double to, {int sub = 1}) {
  final now = DateTime.now();
  return PriceChange(
    subscriptionId: sub,
    oldAmount: from,
    newAmount: to,
    currency: 'TRY',
    changedAt: DateTime(now.year, now.month, now.day).subtract(
      const Duration(days: 20),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('zamlanan abonelik kartında eski ve yeni fiyat yüzdesiyle görünür', (
    tester,
  ) async {
    await pumpApp(
      tester,
      subs: [_spotify()],
      priceChanges: [_recent(100, 140)],
    );

    final note = find.byKey(const Key('price-change-note'));
    expect(note, findsOneWidget);
    final text = tester.widget<Text>(note).data!;
    expect(text, startsWith('Zamlandı'));
    expect(text, contains(formatMoney(100, 'TRY')));
    expect(text, contains(formatMoney(140, 'TRY')));
    expect(text, contains('↑ %40'));
  });

  testWidgets('fiyatı düşen abonelik Fiyat düştü olarak görünür', (tester) async {
    await pumpApp(
      tester,
      subs: [_spotify(amount: 80)],
      priceChanges: [_recent(100, 80)],
    );

    final text =
        tester.widget<Text>(find.byKey(const Key('price-change-note'))).data!;
    expect(text, startsWith('Fiyat düştü'));
    expect(text, contains('↓ %20'));
  });

  testWidgets('değişikliği olmayan abonelikte zam notu çıkmaz', (tester) async {
    await pumpApp(tester, subs: [_spotify()]);
    expect(find.byKey(const Key('price-change-note')), findsNothing);
  });

  testWidgets('bir yıldan eski zam kartta gösterilmez', (tester) async {
    final old = PriceChange(
      subscriptionId: 1,
      oldAmount: 100,
      newAmount: 140,
      currency: 'TRY',
      changedAt: DateTime.now().subtract(const Duration(days: 500)),
    );
    await pumpApp(tester, subs: [_spotify()], priceChanges: [old]);
    expect(find.byKey(const Key('price-change-note')), findsNothing);
  });

  testWidgets('özet ekranı son 12 aydaki zamları yüzdeye göre sıralar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      subs: [
        _spotify(),
        Subscription(
          id: 2,
          name: 'Netflix',
          amount: 230,
          period: BillingPeriod.monthly,
          startDate: DateTime(2026, 1, 20),
          category: 'Eğlence',
        ),
      ],
      priceChanges: [
        _recent(100, 140),
        _recent(200, 230, sub: 2),
      ],
    );

    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('price-changes-section')),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Son 12 ayda fiyat değişimleri'), findsOneWidget);
    expect(find.text('↑ %40'), findsOneWidget);
    expect(find.text('↑ %15'), findsOneWidget);
    final spotifyY = tester.getTopLeft(find.text('Spotify').last).dy;
    final netflixY = tester.getTopLeft(find.text('Netflix').last).dy;
    expect(spotifyY, lessThan(netflixY));
  });

  testWidgets('değişiklik yoksa özet ekranında zam bölümü çıkmaz', (tester) async {
    await pumpApp(tester, subs: [_spotify()]);
    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price-changes-section')), findsNothing);
  });
}
