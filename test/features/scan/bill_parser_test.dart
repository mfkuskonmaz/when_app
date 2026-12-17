import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/scan/domain/bill_parser.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';

void main() {
  group('parseBill — servis adı', () {
    test('Netflix makbuzu: ad, kategori ve site dolar', () {
      const text = '''
Netflix
Üyelik Makbuzu
Plan: Standart
Toplam: 229,99 TL
Yenileme tarihi: 25.12.2026
''';
      final bill = parseBill(text);
      expect(bill.name, 'Netflix');
      expect(bill.category, 'Eğlence');
      expect(bill.website, 'netflix.com');
      expect(bill.variableAmount, isFalse);
      expect(bill.amount, 229.99);
      expect(bill.currency, 'TRY');
      expect(bill.date, DateTime(2026, 12, 25));
    });

    test('Hepsiburada ve Trendyol bilinen platformlar olarak eşleşir', () {
      final hb = parseBill('Hepsiburada Premium\nTutar: 49,90 TL');
      expect(hb.name, 'Hepsiburada Premium');
      expect(hb.website, 'hepsiburada.com');
      expect(hb.variableAmount, isFalse);

      final ty = parseBill('Trendyol Plus Üyelik\n59,90 TL');
      expect(ty.name, 'Trendyol');
      expect(ty.website, 'trendyol.com');
      expect(ty.variableAmount, isFalse);
    });

    test('İGDAŞ faturası katlanmış yazıda da değişken işaretlenir', () {
      const text = '''
IGDAS DOGALGAZ FATURASI
Abone No: 4412345678
Son Ödeme Tarihi: 28.12.2026
Ödenecek Tutar: 1.450,75 TL
''';
      final bill = parseBill(text);
      expect(bill.name, 'İGDAŞ');
      expect(bill.category, 'Fatura');
      expect(bill.variableAmount, isTrue);
      expect(bill.amount, 1450.75);
      expect(bill.date, DateTime(2026, 12, 28));
    });

    test('Turkcell faturası sabittir', () {
      const text = '''
TURKCELL FATURA BILGILENDIRME
Fatura Tutarı: 420,00 TL
Son Ödeme Tarihi: 15.01.2027
''';
      final bill = parseBill(text);
      expect(bill.name, 'Turkcell');
      expect(bill.category, 'Fatura');
      expect(bill.variableAmount, isFalse);
    });

    test('bilinmeyen servis ad boş döner', () {
      final bill = parseBill('Yerel Spor Salonu\nToplam: 850 TL');
      expect(bill.name, isNull);
      expect(bill.amount, 850);
    });

    test('kelime sınırı: Netflixer eşleşmez', () {
      final bill = parseBill('Netflixer aboneliği\nToplam: 100 TL');
      expect(bill.name, isNull);
    });

    test('katalogdaki Duolingo yedek olarak bulunur', () {
      const text = '''
Duolingo Super
Total: \$9.99
Renews on Dec 17, 2026
''';
      final bill = parseBill(text);
      expect(bill.name, 'Duolingo');
      expect(bill.category, isNull);
      expect(bill.website, isNull);
      expect(bill.variableAmount, isFalse);
    });

    test('katalog yedeğinde 4 harften kısa adlar ve apple eşleşmez', () {
      final appleReceipt = parseBill('Apple Receipt\nTotal: \$4.99');
      expect(appleReceipt.name, isNull);

      final shortWord = parseBill('X ödemesi\nToplam: 100 TL');
      expect(shortWord.name, isNull);
    });
  });

  group('parseBill — tutar ve para birimi', () {
    test('Türkçe binlik ve kuruş biçimi: Ödenecek Tutar: 1.234,56 TL', () {
      final bill = parseBill('Ödenecek Tutar: 1.234,56 TL');
      expect(bill.amount, 1234.56);
      expect(bill.currency, 'TRY');
    });

    test('₺ öneki: Toplam ₺229,99', () {
      final bill = parseBill('Toplam ₺229,99');
      expect(bill.amount, 229.99);
      expect(bill.currency, 'TRY');
    });

    test('Dolar biçimi: Total: \$9.99', () {
      final bill = parseBill('Total: \$9.99');
      expect(bill.amount, 9.99);
      expect(bill.currency, 'USD');
    });

    test('Euro biçimi: € 4,99', () {
      final bill = parseBill('€ 4,99');
      expect(bill.amount, 4.99);
      expect(bill.currency, 'EUR');
    });

    test('bitişik TL ve önek TRY biçimleri', () {
      final a = parseBill('229,99TL');
      expect(a.amount, 229.99);
      expect(a.currency, 'TRY');

      final b = parseBill('TRY 1.299,00');
      expect(b.amount, 1299.0);
      expect(b.currency, 'TRY');
    });

    test('etiketsiz metinde birden çok para işaretli tutardan en büyüğü alınır', () {
      const text = '''
Paket ücreti: 190,00 TL
KDV: 39,99 TL
Genel: 229,99 TL
''';
      final bill = parseBill(text);
      expect(bill.amount, 229.99);
      expect(bill.currency, 'TRY');
    });

    test('ara toplam atlanır, genel toplam alınır', () {
      const text = '''
Ara toplam: 190,00 TL
KDV: 39,99 TL
Toplam: 229,99 TL
''';
      final bill = parseBill(text);
      expect(bill.amount, 229.99);
      expect(bill.currency, 'TRY');
    });

    test('abone numarası ve tarihler tutar sayılmaz', () {
      const text = '''
Abone No: 4412345678
Fatura Tarihi: 17.12.2026
Müşteri Kodu: 998877
''';
      final bill = parseBill(text);
      expect(bill.amount, isNull);
    });

    test('etiketli satırda para birimi işareti yoksa TRY varsayılır', () {
      final bill = parseBill('Ödenecek Tutar: 345,50');
      expect(bill.amount, 345.5);
      expect(bill.currency, 'TRY');
    });
  });

  group('parseBill — tarih', () {
    test('etiketli tarih etiketsiz tarihten önce gelir', () {
      const text = '''
Fatura Düzenleme: 01.12.2026
Son Ödeme Tarihi: 25.12.2026
''';
      final bill = parseBill(text);
      expect(bill.date, DateTime(2026, 12, 25));
    });

    test('İngilizce ay adlı tarih: Renews on Dec 17, 2026', () {
      final bill = parseBill('Renews on Dec 17, 2026');
      expect(bill.date, DateTime(2026, 12, 17));
    });

    test('Türkçe ay adlı tarih: Yenileme tarihi: 17 Aralık 2026', () {
      final bill = parseBill('Yenileme tarihi: 17 Aralık 2026');
      expect(bill.date, DateTime(2026, 12, 17));
    });

    test('eğik çizgili tarih: 17/01/2027', () {
      final bill = parseBill('Sonraki ödeme 17/01/2027');
      expect(bill.date, DateTime(2027, 1, 17));
    });

    test('geçersiz tarih 31.02.2026 atlanır, sonraki geçerli tarih alınır', () {
      const text = '''
Tarih: 31.02.2026
Son Ödeme Tarihi: 15.03.2026
''';
      final bill = parseBill(text);
      expect(bill.date, DateTime(2026, 3, 15));
    });
  });

  group('parseBill — dönem ve boş metin', () {
    test('yıllık ve haftalık dönemler algılanır, yoksa null döner', () {
      expect(parseBill('Yıllık plan 999 TL').period, BillingPeriod.yearly);
      expect(parseBill('Annual subscription \$99.00').period, BillingPeriod.yearly);
      expect(parseBill('Weekly pass \$4.99').period, BillingPeriod.weekly);
      expect(parseBill('Netflix 229,99 TL').period, isNull);
    });

    test('boş metin isEmpty döner', () {
      expect(parseBill('').isEmpty, isTrue);
      expect(parseBill('   \n  ').isEmpty, isTrue);
    });
  });
}
