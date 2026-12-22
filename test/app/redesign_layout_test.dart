import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:when_app/app/app_nav_bar.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../helpers/pump_app.dart';

final _now = DateTime.now();

Subscription _sub(
  String name,
  int inDays, {
  String category = 'Eğlence',
  String currency = 'TRY',
  double amount = 12345.67,
  bool isActive = true,
}) => Subscription(
  id: name.hashCode,
  name: name,
  amount: amount,
  currency: currency,
  period: BillingPeriod.yearly,
  startDate: DateTime(_now.year, _now.month, _now.day + inDays),
  category: category,
  isActive: isActive,
);

final _subs = [
  _sub('Yakın', 2),
  _sub('Uzak', 60, category: 'Yazılım', currency: 'USD'),
  _sub('Duran', 5, isActive: false),
];

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(AppNavBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
    // Taşma ölçümü gerçek harf genişlikleriyle yapılsın.
    final loader = FontLoader('PlusJakartaSans');
    for (final file in Directory('assets/fonts').listSync().whereType<File>()) {
      if (!file.path.endsWith('.ttf')) continue;
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  });

  testWidgets('ödemeler gruplanır, boş grubun başlığı görünmez', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, subs: _subs);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(find.text('Bu ay'), findsNothing);
    expect(top('Bu hafta'), lessThan(top('Yakın')));
    expect(top('Yakın'), lessThan(top('Daha sonra')));
    expect(top('Daha sonra'), lessThan(top('Uzak')));
    expect(top('Uzak'), lessThan(top('Duraklatılanlar (1)')));
  });

  testWidgets('sonuçsuz arama temizlenince liste geri gelir', (tester) async {
    await pumpApp(tester, subs: _subs);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Sonuç bulunamadı'), findsOneWidget);
    await tester.tap(find.byTooltip('Temizle'));
    await tester.pumpAndSettle();
    expect(find.text('Yakın'), findsOneWidget);
  });

  testWidgets('takvimde gün adları satıra sığar', (tester) async {
    await pumpApp(tester, subs: _subs);
    await _openTab(tester, 'Takvim');
    final calendar = tester.widget<TableCalendar<Subscription>>(
      find.byType(TableCalendar<Subscription>),
    );
    expect(
      tester.getSize(find.text('Pzt')).height,
      lessThan(calendar.daysOfWeekHeight),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('dar ekran ve büyük yazıda taşma yok ($brightness)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, subs: _subs, platformBrightness: brightness);
      expect(tester.takeException(), isNull, reason: 'Ana sayfa');
      for (final tab in ['Takvim', 'Özet', 'Ayarlar']) {
        await _openTab(tester, tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
      await _openTab(tester, 'Ana sayfa');
      await tester.tap(find.byKey(const Key('add-fab')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Form');
    });
  }
}
