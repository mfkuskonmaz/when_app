import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/features/subscriptions/domain/service_templates.dart';
import 'package:when_app/features/subscriptions/domain/template_country.dart';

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
    ServiceTemplate resolved(ServiceTemplate t, TemplateCountry country) =>
        t.resolve(country: country, billName: (b) => b.name);

    test('şablonlar geçerli kategori, para birimi ve benzersiz ad taşır', () {
      const validCurrencies = {'TRY', 'USD', 'EUR', 'GBP'};
      const validCategories = {
        'Eğlence',
        'Müzik',
        'Yazılım',
        'Fatura',
        'Eğitim',
        'Diğer',
      };
      for (final t in serviceTemplates) {
        final r = resolved(t, TemplateCountry.tr);
        expect(r.name.trim(), isNotEmpty);
        expect(validCurrencies, contains(r.currency), reason: r.name);
        expect(validCategories, contains(r.category), reason: r.name);
      }
      for (final country in TemplateCountry.values) {
        final names = serviceTemplates
            .where((t) => t.isIn(country))
            .map((t) => resolved(t, country).name)
            .toList();
        expect(names.toSet(), hasLength(names.length), reason: country.name);
        // Her ülkenin kendine özgü servisleri de olmalı.
        expect(
          serviceTemplates.where((t) => t.countries.contains(country)).length,
          greaterThanOrEqualTo(10),
          reason: country.name,
        );
      }
    });

    test('para birimi ülkeden gelir, yabancı servis kendi birimini korur', () {
      ServiceTemplate named(String name) =>
          serviceTemplates.firstWhere((t) => t.name == name);
      expect(
        resolved(named('Netflix'), TemplateCountry.uk).currency,
        'GBP',
      );
      expect(resolved(named('ChatGPT'), TemplateCountry.fr).currency, 'USD');
      expect(resolved(named('Canal+'), TemplateCountry.tr).currency, 'EUR');
    });

    test('ülke filtresi süzer, arama tüm ülkelerde bulur', () {
      List<String> names({String query = '', TemplateCountry? country}) =>
          filterServiceTemplates(
            serviceTemplates,
            query: query,
            country: country,
          ).map((t) => t.name).toList();

      final germany = names(country: TemplateCountry.de);
      expect(germany.first, isNot('Netflix'));
      expect(germany, containsAll(['RTL+', 'Netflix', 'DAZN']));
      expect(germany, isNot(contains('Canal+')));
      expect(names(query: 'canal', country: TemplateCountry.de), ['Canal+']);
      expect(names(query: 'pais', country: TemplateCountry.tr), ['El País']);
      expect(names(query: 'equipe'), ["L'Équipe"]);
      expect(names(), hasLength(serviceTemplates.length));
    });

    test('kategori filtresi doğru çalışır', () {
      final music = filterServiceTemplates(
        serviceTemplates,
        category: 'Müzik',
        country: TemplateCountry.tr,
      );
      expect(
        music.map((t) => t.name).toSet(),
        {'Spotify', 'YouTube Music', 'Apple Music'},
      );
    });

    test('dilin ülkesi bulunur', () {
      expect(countryFor('de'), TemplateCountry.de);
      expect(countryFor('en', deviceCountry: 'GB'), TemplateCountry.uk);
      expect(countryFor('en', deviceCountry: 'TR'), TemplateCountry.us);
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
