import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/statement_import/domain/statement_parser.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

void main() {
  group('parseStatement', () {
    test('Türk banka ekstresinden bilinen abonelikleri ayıklar, alışverişleri atlar', () {
      const statement = '''
GARANTI BBVA KREDI KARTI EKSTRESI
Tarih       Islem Aciklamasi                      Tutar
15.12.2026  NETFLIX.COM ISTANBUL TR              229,99
12/12/2026  SPOTIFY P2341234 STOCKHOLM           59,99 TL
14.12.2026  MIGROS TICARET A.S.                  1.245,50
05.12.2026  GOOGLE *YouTubePremium               79,99
18.12.2026  APPLE.COM/BILL ITUNES.COM            49,99 TL
20.12.2026  OPENAI *CHATGPT SUBSCR               20,00 USD
03.12.2026  CLAUDE.AI SUBSCRIPTION               20.00 \$
10.12.2026  AMAZON PRIME*TR                      39,00
09.12.2026  IGDAS DOGALGAZ                       1.450,75 TL
''';

      final items = parseStatement(statement);
      final byName = {for (final c in items) c.name: c};

      expect(byName.keys, containsAll([
        'Netflix',
        'Spotify',
        'YouTube Premium',
        'iCloud',
        'ChatGPT',
        'Claude',
        'Amazon Prime',
        'İGDAŞ',
      ]));
      expect(items.length, 8);

      expect(byName['Netflix']!.amount, 229.99);
      expect(byName['Netflix']!.currency, 'TRY');
      expect(byName['Netflix']!.date, DateTime(2026, 12, 15));
      expect(byName['Netflix']!.category, 'Eğlence');

      expect(byName['Spotify']!.amount, 59.99);
      expect(byName['Spotify']!.date, DateTime(2026, 12, 12));

      expect(byName['ChatGPT']!.amount, 20.0);
      expect(byName['ChatGPT']!.currency, 'USD');

      expect(byName['Claude']!.amount, 20.0);
      expect(byName['Claude']!.currency, 'USD');

      expect(byName['İGDAŞ']!.variableAmount, isTrue);
      expect(byName['İGDAŞ']!.amount, 0);
      expect(byName['İGDAŞ']!.category, 'Fatura');
    });

    test('normal Amazon, Hepsiburada ve Trendyol alışverişleri abonelik sayılmaz', () {
      const statement = '''
01.12.2026  TRENDYOL.COM ISTANBUL                1.850,00
02.12.2026  HEPSIBURADA.COM                      2.400,00
03.12.2026  AMAZON.COM.TR                        990,00
04.12.2026  HEPSIBURADA PREMIUM                  49,90
05.12.2026  TRENDYOL PLUS                        59,90
''';

      final items = parseStatement(statement);
      expect(items.map((e) => e.name).toSet(), {
        'Hepsiburada Premium',
        'Trendyol Plus',
      });
    });

    test('iade ve negatif tutarlı satırlar atlanır', () {
      const statement = '''
10.12.2026  NETFLIX.COM IADE                    -229,99
11.12.2026  SPOTIFY REFUND                       59,99
12.12.2026  DISNEY+                              164,90-
13.12.2026  EXXEN                                160,90 A
14.12.2026  YOUTUBE MUSIC                        59,99
''';

      final items = parseStatement(statement);
      expect(items.length, 1);
      expect(items.single.name, 'YouTube Music');
      expect(items.single.amount, 59.99);
    });

    test('aynı servis birden fazla kez geçerse en güncel tarihli işlem tutulur', () {
      const statement = '''
15.11.2026  NETFLIX.COM                          199,99
15.12.2026  NETFLIX.COM                          229,99
''';

      final items = parseStatement(statement);
      expect(items.length, 1);
      expect(items.single.amount, 229.99);
      expect(items.single.date, DateTime(2026, 12, 15));
    });

    test('kısa yıl (dd.mm.yy) ve alt satıra taşan tutar okunur', () {
      const statement = '''
15.12.26
NETFLIX.COM ISTANBUL
229,99 TL
''';

      final items = parseStatement(statement);
      expect(items.length, 1);
      expect(items.single.name, 'Netflix');
      expect(items.single.amount, 229.99);
      expect(items.single.date, DateTime(2026, 12, 15));
    });

    test('tutar içermeyen tanıtım/başlık satırları abonelik sayılmaz', () {
      const statement = '''
Netflix ve Spotify harcamalarınızda %10 puan kazanın!
''';
      expect(parseStatement(statement), isEmpty);
    });

    test('marka kataloğundaki diğer servisler (Duolingo, Notion) bulunur', () {
      const statement = '''
11.12.2026  DUOLINGO SUPER                       12,99 USD
12.12.2026  NOTION LABS INC                      10.00 \$
''';
      final items = parseStatement(statement);
      expect(items.map((e) => e.name).toSet(), {'Duolingo', 'Notion'});
    });

    test('markExistingCandidates mevcut abonelikleri işaretler ve sona alır', () {
      final candidates = parseStatement('''
15.12.2026  NETFLIX.COM                          229,99
10.12.2026  SPOTIFY                              59,99
''');
      final existing = [
        Subscription(
          name: 'Netflix',
          amount: 229.99,
          period: BillingPeriod.monthly,
          startDate: DateTime(2026, 1, 15),
        ),
      ];

      final marked = markExistingCandidates(candidates, existing);
      expect(marked.first.name, 'Spotify');
      expect(marked.first.alreadyExists, isFalse);
      expect(marked.last.name, 'Netflix');
      expect(marked.last.alreadyExists, isTrue);
    });

    test('PDF sütunları boşluksuz yapışıksa ve tutar 3 satır aşağıdaysa da ayıklar', () {
      const syncfusionLayout = '''
ÖRNEK FİNANS BANKASI A.Ş.
Hesap Hareketleri
Tarihİşlem AçıklamasıSektör / KategoriTutar (TL)
02.12.2026MİGROS TİCARET A.Ş. İSTANBULMarket1.450,00
05.12.2026NETFLIX.COM AMSTERDAM NL
Dijital Platform /
Abonelik
229,99
09.12.2026SHELL AKARYAKIT İSTASYONUAkaryakıt1.200,00
11.12.2026SPOTIFY AB STOCKHOLM SE
Dijital Platform /
Abonelik
59,99
14.12.2026KAHVE DÜNYASI KADIKÖYYeme & İçme185,00
Dönem Borcu3.124,98 TL
''';

      final items = parseStatement(syncfusionLayout);
      expect(items, hasLength(2));
      final byName = {for (final c in items) c.name: c};

      expect(byName['Netflix']!.amount, 229.99);
      expect(byName['Netflix']!.currency, 'TRY');
      expect(byName['Netflix']!.date, DateTime(2026, 12, 5));

      expect(byName['Spotify']!.amount, 59.99);
      expect(byName['Spotify']!.currency, 'TRY');
      expect(byName['Spotify']!.date, DateTime(2026, 12, 11));
    });
  });
}
