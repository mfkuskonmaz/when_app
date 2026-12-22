import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/core/widgets/app_card.dart';
import 'package:when_app/features/logos/presentation/subscription_avatar.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../../helpers/pump_app.dart';

Subscription _sub(
  String name, {
  String category = 'Eğlence',
  DateTime? start,
}) => Subscription(
  id: name.hashCode,
  name: name,
  amount: 100,
  period: BillingPeriod.monthly,
  startDate: start ?? DateTime(2026, 1, 20),
  category: category,
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('takvimde ödemesi olan gün seçilince avatar kartta görünür', (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpApp(
      tester,
      subs: [_sub('Netflix', start: DateTime(now.year, now.month, now.day))],
    );
    await tester.tap(find.text('Takvim'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppCard),
        matching: find.byType(SubscriptionAvatar),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('özet ekranı koyu temada da hatasız çizilir', (tester) async {
    await pumpApp(
      tester,
      subs: [
        _sub('Netflix'),
        _sub('Spotify', category: 'Müzik'),
      ],
      platformBrightness: Brightness.dark,
    );
    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ayarlar bölümleri kart içinde gruplanır', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    for (final t in [
      'Bildirimler',
      'Görünüm',
      'Logolar',
      'Güvenlik',
      'Geliştirici',
    ]) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.byType(AppCard), findsNWidgets(6));
  });

  testWidgets('tüm abonelikler denemedeyse boş grafik yerine açıklama görünür',
      (tester) async {
    final now = DateTime.now();
    await pumpApp(tester, subs: [
      Subscription(
        id: 1,
        name: 'Deneme',
        amount: 100,
        period: BillingPeriod.monthly,
        startDate: DateTime(now.year, now.month, now.day),
        trialEndDate: DateTime(now.year, now.month, now.day + 10),
      ),
    ]);
    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(find.byType(PieChart), findsNothing);
    expect(find.textContaining('deneme sürecinde'), findsOneWidget);
  });

  testWidgets('tüm abonelikler değişkense özet ekranı çökmez', (tester) async {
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
    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Özet için önce bir abonelik ekle'), findsOneWidget);
  });

  testWidgets('değişken-yalnız para birimi seçenek olarak görünmez', (
    tester,
  ) async {
    await pumpApp(tester, subs: [
      _sub('Netflix'),
      Subscription(
        id: 2,
        name: 'Bulut',
        amount: 0,
        currency: 'USD',
        period: BillingPeriod.monthly,
        startDate: DateTime(2026, 1, 20),
        category: 'Fatura',
        isVariableAmount: true,
      ),
    ]);
    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('USD'), findsNothing);
  });
}
