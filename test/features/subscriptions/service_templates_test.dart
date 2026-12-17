import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/features/subscriptions/domain/service_templates.dart';

import '../../helpers/pump_app.dart';

String _fieldText(WidgetTester tester, Finder finder) {
  final editable = tester.widget<EditableText>(
    find.descendant(of: finder, matching: find.byType(EditableText)),
  );
  return editable.controller.text;
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('serviceTemplates kataloğu', () {
    test('31 şablon geçerli kategori ve para birimi taşır', () {
      const validCurrencies = {'TRY', 'USD', 'EUR'};
      const validCategories = {
        'Eğlence',
        'Müzik',
        'Yazılım',
        'Fatura',
        'Eğitim',
        'Diğer',
      };
      expect(serviceTemplates, hasLength(31));
      for (final t in serviceTemplates) {
        expect(t.name.trim(), isNotEmpty);
        expect(validCurrencies.contains(t.currency), isTrue, reason: t.name);
        expect(validCategories.contains(t.category), isTrue, reason: t.name);
      }
    });

    test('Türkçe katlama ve kategori filtresi doğru çalışır', () {
      final gas = filterServiceTemplates(serviceTemplates, query: 'dogalgaz');
      expect(gas.single.name, 'Doğalgaz Faturası');
      expect(gas.single.isVariableAmount, isTrue);

      final music = filterServiceTemplates(serviceTemplates, category: 'Müzik');
      expect(
        music.map((t) => t.name).toSet(),
        {'Spotify', 'YouTube Music', 'Apple Music'},
      );
    });
  });

  group('Şablondan hızlı ekleme akışı', () {
    testWidgets('boş ana ekrandan şablon seçince form dolu açılır, tutar boş ve odaklıdır', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('empty-template-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('template-search-field')),
        'ChatGPT',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'ChatGPT'));
      await tester.pumpAndSettle();

      expect(find.text('Yeni abonelik'), findsOneWidget);
      expect(
        _fieldText(tester, find.widgetWithText(TextFormField, 'Ad')),
        'ChatGPT',
      );
      expect(_fieldText(tester, find.byKey(const Key('amount-field'))), '');
      expect(find.text('USD'), findsOneWidget);
      expect(find.text('Yazılım'), findsOneWidget);

      final amountEditable = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('amount-field')),
          matching: find.byType(EditableText),
        ),
      );
      expect(amountEditable.focusNode.hasFocus, isTrue);
    });

    testWidgets('formdaki Şablondan seç ile elektrik faturası değişken açılır', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('add-fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('template-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('template-search-field')),
        'Elektrik',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elektrik Faturası'));
      await tester.pumpAndSettle();

      expect(
        _fieldText(tester, find.widgetWithText(TextFormField, 'Ad')),
        'Elektrik Faturası',
      );
      final tile = tester.widget<SwitchListTile>(
        find.byKey(const Key('variable-switch')),
      );
      expect(tile.value, isTrue);
      expect(find.byKey(const Key('amount-field')), findsNothing);
      expect(find.text('Fatura'), findsOneWidget);
    });
  });
}
