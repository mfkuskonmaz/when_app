import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/app_nav_bar.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/notifications/domain/monthly_summary_reminder.dart';
import 'package:when_app/features/notifications/domain/reminder_schedule.dart';
import 'package:when_app/features/settings/data/language_providers.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

import '../helpers/pump_app.dart';

final _now = DateTime.now();

Subscription _sub(
  String name,
  int inDays,
  String category, {
  bool variable = false,
  bool active = true,
  bool trial = false,
}) {
  final day = DateTime(_now.year, _now.month, _now.day + inDays);
  return Subscription(
    id: name.hashCode,
    name: name,
    amount: variable ? 0 : 1234.56,
    period: BillingPeriod.monthly,
    startDate: day,
    category: category,
    isVariableAmount: variable,
    isActive: active,
    trialEndDate: trial ? day : null,
  );
}

final _subs = [
  _sub('Netflix', 2, 'Eğlence'),
  _sub('Strom', 5, 'Fatura', variable: true),
  _sub('Claude', 12, 'Yazılım', trial: true),
  _sub('Dropbox', 3, 'Diğer', active: false),
];

Future<void> _openTab(WidgetTester tester, int index) async {
  await tester.tap(
    find
        .descendant(
          of: find.byType(AppNavBar),
          matching: find.byType(InkWell),
        )
        .at(index),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    final loader = FontLoader('PlusJakartaSans');
    for (final file in Directory('assets/fonts').listSync().whereType<File>()) {
      if (!file.path.endsWith('.ttf')) continue;
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  });
  tearDown(() => Intl.defaultLocale = null);

  test('beş dilde de aynı anahtarlar ve yer tutucular var', () {
    Map<String, dynamic> read(String code) =>
        jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
            as Map<String, dynamic>;
    final template = read('tr');
    final keys = template.keys.where((k) => !k.startsWith('@')).toSet();
    for (final code in appLanguages.keys) {
      final arb = read(code);
      expect(arb.keys.where((k) => !k.startsWith('@')).toSet(), keys);
      for (final key in keys) {
        final value = arb[key] as String;
        expect(value.trim(), isNotEmpty, reason: '$code/$key');
        final meta = template['@$key'] as Map<String, dynamic>?;
        for (final p in (meta?['placeholders'] as Map? ?? {}).keys) {
          expect(value, contains('{$p}'), reason: '$code/$key');
        }
      }
    }
  });

  test('sistem dili desteklenmiyorsa İngilizce, seçim varsa o kullanılır', () {
    const it = Locale('it');
    const fr = Locale('fr', 'CA');
    expect(resolveLanguage(null, const [it]), 'en');
    expect(resolveLanguage(null, const [it, fr]), 'fr');
    expect(resolveLanguage('es', const [fr]), 'es');
  });

  test('biçimler ve bildirimler etkin dili izler', () {
    // Bölünmez boşluklar karşılaştırma için sadeleştirilir.
    String plain(String s) => s.replaceAll(RegExp('[\u00A0\u202F]'), ' ');
    Intl.defaultLocale = 'en';
    expect(formatPercent(15), '15%');
    expect(daysLeftLabel(1), 'Tomorrow');
    expect(reminderTitle(3, 'Netflix'), 'Payment due in 3 days: Netflix');
    expect(formatMoney(1234.5, 'GBP'), '£1,234.50');

    Intl.defaultLocale = 'de';
    expect(plain(formatPercent(15)), '15 %');
    expect(plain(formatMoney(1234.5, 'EUR')), '1.234,50 €');
    expect(formatMonth(DateTime(2026, 12)), 'Dezember 2026');

    Intl.defaultLocale = 'fr';
    expect(formatMonth(DateTime(2026, 12)), 'Décembre 2026');
    expect(reminderTitle(1, 'Canal+'), 'Paiement demain : Canal+');
    final summary = upcomingMonthlySummaries(
      [_sub('Netflix', 2, 'Eğlence')],
      now: _now,
    ).first;
    expect(summary.body, contains('ce mois-ci'));
  });

  testWidgets('dil ayarlardan değişir, saklanır ve sisteme döner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, subs: _subs);
    await _openTab(tester, 3);
    await tester.tap(find.byKey(const Key('language-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-de')));
    await tester.pumpAndSettle();

    expect(find.text('Einstellungen'), findsWidgets);
    expect(find.text('Deutsch'), findsOneWidget);
    await _openTab(tester, 0);
    expect(find.text('Diese Woche'), findsOneWidget);
    expect(find.text('Rechnungen'), findsOneWidget);
    expect(find.textContaining('Bu hafta'), findsNothing);

    await _openTab(tester, 3);
    await tester.tap(find.byKey(const Key('language-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-system')));
    await tester.pumpAndSettle();
    // Test ortamının sistem dili İngilizcedir.
    expect(find.text('System language'), findsOneWidget);
  });

  testWidgets('şablonlar dilin ülkesiyle açılır ve ülke değiştirilebilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, language: 'fr');
    await tester.tap(find.byKey(const Key('empty-template-button')));
    await tester.pumpAndSettle();
    expect(find.text('Canal+'), findsOneWidget);
    expect(find.text('Exxen'), findsNothing);

    await tester.tap(find.byKey(const Key('template-country-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('country-tr')));
    await tester.pumpAndSettle();
    expect(find.text('Exxen'), findsOneWidget);
    expect(find.text('Canal+'), findsNothing);
  });

  for (final code in appLanguages.keys) {
    testWidgets('$code: dar ekran ve büyük yazıda taşma yok', (tester) async {
      tester.view.physicalSize = const Size(340, 720);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, subs: _subs, language: code);
      expect(tester.takeException(), isNull, reason: 'ana sayfa');
      for (var i = 1; i < 4; i++) {
        await _openTab(tester, i);
        expect(tester.takeException(), isNull, reason: 'sekme $i');
      }
      await tester.drag(find.byType(ListView).last, const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'ayarlar sonu');
      await _openTab(tester, 0);
      await tester.tap(find.byKey(const Key('add-fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('template-button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'form ve şablonlar');
    });
  }
}
