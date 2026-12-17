import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:when_app/app/app_nav_bar.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('takvim butonu takvim ekranı açılır ve oklar ayı değiştirir', (tester) async {
    await pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(AppNavBar),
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
    expect(find.text(nextMonth), findsOneWidget);

    await tester.tap(find.byTooltip('Önceki ay'));
    await tester.pumpAndSettle();
    expect(find.text(thisMonth), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('değişken kayıt ay toplamına girmez', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await pumpApp(tester, subs: [
      Subscription(
        id: 1,
        name: 'Netflix',
        amount: 100,
        currency: 'TRY',
        period: BillingPeriod.monthly,
        startDate: today,
      ),
      Subscription(
        id: 2,
        name: 'Elektrik',
        amount: 50,
        currency: 'TRY',
        period: BillingPeriod.monthly,
        startDate: today,
        category: 'Fatura',
        isVariableAmount: true,
      ),
      Subscription(
        id: 3,
        name: 'Su',
        amount: 0,
        currency: 'USD',
        period: BillingPeriod.monthly,
        startDate: today,
        category: 'Fatura',
        isVariableAmount: true,
      ),
    ]);

    await tester.tap(
      find.descendant(
        of: find.byType(AppNavBar),
        matching: find.text('Takvim'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(formatMoney(100, 'TRY')), findsWidgets);
    expect(find.textContaining(formatMoney(150, 'TRY')), findsNothing);
    expect(find.textContaining('0,00 \$'), findsNothing);
  });

  testWidgets('değişken kayıt gün listesinde Tutar değişken gösterir', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await pumpApp(tester, subs: [
      Subscription(
        id: 1,
        name: 'Elektrik',
        amount: 0,
        currency: 'TRY',
        period: BillingPeriod.monthly,
        startDate: today,
        category: 'Fatura',
        isVariableAmount: true,
      ),
    ]);

    await tester.tap(
      find.descendant(
        of: find.byType(AppNavBar),
        matching: find.text('Takvim'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tutar değişken'), findsOneWidget);
    expect(find.textContaining('0,00'), findsNothing);
  });
}
