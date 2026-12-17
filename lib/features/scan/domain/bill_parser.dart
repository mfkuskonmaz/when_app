import '../../logos/domain/brand_catalog.dart';
import '../../logos/domain/text_normalize.dart';
import '../../subscriptions/domain/billing_period.dart';
import 'known_services.dart';
import 'scanned_bill.dart';

final RegExp _wordSeparator = RegExp(r'[^\p{L}\p{N}+]+', unicode: true);

final List<({List<String> tokens, int charLen, KnownService service})>
    _knownServiceCandidates = _buildKnownServiceCandidates();

final List<({List<String> tokens, int charLen, Brand brand})>
    _brandFallbackCandidates = _buildBrandFallbackCandidates();

List<({List<String> tokens, int charLen, KnownService service})>
    _buildKnownServiceCandidates() {
  final list = <({List<String> tokens, int charLen, KnownService service})>[];
  for (final s in knownServices) {
    for (final label in [s.name, ...s.aliases]) {
      final tokens = _tokenize(label);
      if (tokens.isEmpty) continue;
      list.add((
        tokens: tokens,
        charLen: tokens.fold(0, (sum, t) => sum + t.length),
        service: s,
      ));
    }
  }
  list.sort((a, b) {
    final cmp = b.tokens.length.compareTo(a.tokens.length);
    return cmp != 0 ? cmp : b.charLen.compareTo(a.charLen);
  });
  return list;
}

List<({List<String> tokens, int charLen, Brand brand})>
    _buildBrandFallbackCandidates() {
  final list = <({List<String> tokens, int charLen, Brand brand})>[];
  for (final b in brandCatalog) {
    if (b.slug == 'apple') continue;
    for (final label in [b.name, ...b.aliases]) {
      final norm = normalizeName(label);
      if (norm.length < 4) continue;
      final tokens = _tokenize(label);
      if (tokens.isEmpty) continue;
      list.add((
        tokens: tokens,
        charLen: norm.length,
        brand: b,
      ));
    }
  }
  list.sort((a, b) {
    final cmp = b.charLen.compareTo(a.charLen);
    return cmp != 0 ? cmp : b.tokens.length.compareTo(a.tokens.length);
  });
  return list;
}

List<String> _tokenize(String s) {
  return s
      .split(_wordSeparator)
      .map(normalizeName)
      .where((t) => t.isNotEmpty)
      .toList();
}

bool _containsTokenSequence(List<String> haystack, List<String> needle) {
  if (needle.isEmpty || needle.length > haystack.length) return false;
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    var match = true;
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) {
        match = false;
        break;
      }
    }
    if (match) return true;
  }
  return false;
}

String _foldText(String s) {
  const fold = {
    'ı': 'i',
    'İ': 'i',
    'ş': 's',
    'Ş': 's',
    'ğ': 'g',
    'Ğ': 'g',
    'ü': 'u',
    'Ü': 'u',
    'ö': 'o',
    'Ö': 'o',
    'ç': 'c',
    'Ç': 'c',
  };
  final buf = StringBuffer();
  for (final rune in s.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(fold[ch] ?? ch.toLowerCase());
  }
  return buf.toString();
}

/// Fatura ya da abonelik makbuzu metninden yapısal alanları çıkarır.
ScannedBill parseBill(String text) {
  if (text.trim().isEmpty) return const ScannedBill();

  final tokens = _tokenize(text);
  String? name;
  String? category;
  String? website;
  var variableAmount = false;

  for (final c in _knownServiceCandidates) {
    if (_containsTokenSequence(tokens, c.tokens)) {
      name = c.service.name;
      category = c.service.category;
      website = c.service.website;
      variableAmount = c.service.kind == ServiceKind.variableBill;
      break;
    }
  }

  if (name == null) {
    for (final c in _brandFallbackCandidates) {
      if (_containsTokenSequence(tokens, c.tokens)) {
        name = c.brand.name;
        break;
      }
    }
  }

  final lines = text.split(RegExp(r'\r?\n'));
  final money = _extractAmount(lines, text);
  final date = _extractDate(lines, text);
  final period = _extractPeriod(tokens);

  return ScannedBill(
    name: name,
    category: category,
    website: website,
    amount: money?.amount,
    currency: money?.currency,
    date: date,
    period: period,
    variableAmount: variableAmount,
  );
}

// --- Tutar ve para birimi ---

const _amountLabels = [
  'odenecek tutar',
  'fatura tutari',
  'genel toplam',
  'toplam',
  'tutar',
  'total',
  'amount',
];

const _excludedAmountLabels = [
  'ara toplam',
  'subtotal',
];

final _prefixMoneyPattern = RegExp(
  r'(?<![A-Za-z])(₺|\$|€|TRY|TL|USD|EUR)\s*(\d[\d.,]*)',
  caseSensitive: false,
);

final _suffixMoneyPattern = RegExp(
  r'(\d[\d.,]*)\s*(₺|\$|€|(?:TRY|TL|USD|EUR)(?![A-Za-z]))',
  caseSensitive: false,
);

final _bareNumberPattern = RegExp(r'(?<!\d)(\d[\d.,]*)(?!\d)');

final _plainIntPattern = RegExp(r'^\d+$');
final _singleDecimalPattern = RegExp(r'^\d+[.,]\d{1,2}$');
final _trThousandsPattern = RegExp(r'^\d{1,3}(?:\.\d{3})+(?:,\d{1,2})?$');
final _enThousandsPattern = RegExp(r'^\d{1,3}(?:,\d{3})+(?:\.\d{1,2})?$');

String? _normalizeCurrency(String raw) {
  switch (raw.toUpperCase()) {
    case '₺':
    case 'TL':
    case 'TRY':
      return 'TRY';
    case r'$':
    case 'USD':
      return 'USD';
    case '€':
    case 'EUR':
      return 'EUR';
    default:
      return null;
  }
}

double? _parseMoneyNumber(String raw) {
  // Sondaki noktalama işaretini temizle (ör. "229,99.")
  var s = raw;
  while (s.isNotEmpty && (s.endsWith('.') || s.endsWith(','))) {
    s = s.substring(0, s.length - 1);
  }
  if (s.isEmpty) return null;

  String normalized;
  if (_plainIntPattern.hasMatch(s)) {
    normalized = s;
  } else if (_trThousandsPattern.hasMatch(s)) {
    normalized = s.replaceAll('.', '').replaceAll(',', '.');
  } else if (_enThousandsPattern.hasMatch(s)) {
    normalized = s.replaceAll(',', '');
  } else if (_singleDecimalPattern.hasMatch(s)) {
    normalized = s.replaceAll(',', '.');
  } else {
    return null;
  }

  final value = double.tryParse(normalized);
  if (value == null || !value.isFinite || value <= 0) return null;
  return value;
}

List<({double amount, String currency})> _findCurrencyMarkedAmounts(
  String input,
) {
  final found = <({double amount, String currency})>[];
  for (final m in _prefixMoneyPattern.allMatches(input)) {
    final currency = _normalizeCurrency(m.group(1)!);
    final amount = _parseMoneyNumber(m.group(2)!);
    if (currency != null && amount != null) {
      found.add((amount: amount, currency: currency));
    }
  }
  for (final m in _suffixMoneyPattern.allMatches(input)) {
    final amount = _parseMoneyNumber(m.group(1)!);
    final currency = _normalizeCurrency(m.group(2)!);
    if (currency != null && amount != null) {
      found.add((amount: amount, currency: currency));
    }
  }
  return found;
}

({double amount, String currency})? _findBareAmount(String line) {
  // Tarihleri sayı olarak yakalamamak için önce temizle.
  final withoutDates = line.replaceAll(
    RegExp(r'\b\d{1,2}[./-]\d{1,2}[./-]\d{4}\b'),
    ' ',
  );
  for (final m in _bareNumberPattern.allMatches(withoutDates)) {
    final raw = m.group(1)!;
    // Abone no / müşteri no gibi 8+ haneli düz sayıları atla.
    if (_plainIntPattern.hasMatch(raw) && raw.length >= 7) continue;
    final amount = _parseMoneyNumber(raw);
    if (amount != null) {
      return (amount: amount, currency: 'TRY');
    }
  }
  return null;
}

bool _hasAnyLabel(String foldedLine, List<String> labels) {
  for (final label in labels) {
    if (foldedLine.contains(label)) return true;
  }
  return false;
}

({double amount, String currency})? _extractAmount(
  List<String> lines,
  String fullText,
) {
  // 1. Etiketli satırlar (öncelikli; ara toplam hariç).
  for (var i = 0; i < lines.length; i++) {
    final folded = _foldText(lines[i]);
    if (_hasAnyLabel(folded, _excludedAmountLabels)) continue;
    if (!_hasAnyLabel(folded, _amountLabels)) continue;

    final marked = _findCurrencyMarkedAmounts(lines[i]);
    if (marked.isNotEmpty) return marked.first;

    final bare = _findBareAmount(lines[i]);
    if (bare != null) return bare;

    // Etiket üst satırda, tutar hemen alt satırda olabilir.
    if (i + 1 < lines.length) {
      final nextMarked = _findCurrencyMarkedAmounts(lines[i + 1]);
      if (nextMarked.isNotEmpty) return nextMarked.first;
      final nextBare = _findBareAmount(lines[i + 1]);
      if (nextBare != null) return nextBare;
    }
  }

  // 2. Etiketsiz fallback: para birimi işareti taşıyan en büyük tutar.
  final allMarked = _findCurrencyMarkedAmounts(fullText);
  if (allMarked.isEmpty) return null;
  allMarked.sort((a, b) => b.amount.compareTo(a.amount));
  return allMarked.first;
}

// --- Tarih ---

const _dateLabels = [
  'son odeme tarihi',
  'yenileme tarihi',
  'sonraki odeme',
  'next billing',
  'renews on',
  'due date',
];

const _months = <String, int>{
  // Türkçe
  'ocak': 1, 'oca': 1,
  'subat': 2, 'sub': 2,
  'mart': 3, 'mar': 3,
  'nisan': 4, 'nis': 4,
  'mayis': 5, 'may': 5,
  'haziran': 6, 'haz': 6,
  'temmuz': 7, 'tem': 7,
  'agustos': 8, 'agu': 8,
  'eylul': 9, 'eyl': 9,
  'ekim': 10, 'eki': 10,
  'kasim': 11, 'kas': 11,
  'aralik': 12, 'ara': 12,
  // İngilizce
  'january': 1, 'jan': 1,
  'february': 2, 'feb': 2,
  'march': 3,
  'april': 4, 'apr': 4,
  'june': 6, 'jun': 6,
  'july': 7, 'jul': 7,
  'august': 8, 'aug': 8,
  'september': 9, 'sept': 9, 'sep': 9,
  'october': 10, 'oct': 10,
  'november': 11, 'nov': 11,
  'december': 12, 'dec': 12,
};

final _dmyPattern = RegExp(r'(?<!\d)(\d{1,2})[./-](\d{1,2})[./-](\d{4})(?!\d)');
final _isoPattern = RegExp(r'(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)');
final _dayMonthYearPattern = RegExp(
  r'(?<!\d)(\d{1,2})\s+([a-z]+)\.?\s+(\d{4})(?!\d)',
);
final _monthDayYearPattern = RegExp(
  r'\b([a-z]+)\.?\s+(\d{1,2}),?\s+(\d{4})(?!\d)',
);

DateTime? _validDate(int year, int month, int day) {
  if (year < 2000 || year > 2100) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final d = DateTime(year, month, day);
  if (d.year != year || d.month != month || d.day != day) return null;
  return d;
}

DateTime? _findFirstValidDate(String input) {
  final folded = _foldText(input);
  final candidates = <({int index, DateTime date})>[];

  for (final m in _dmyPattern.allMatches(folded)) {
    final d = _validDate(
      int.parse(m.group(3)!),
      int.parse(m.group(2)!),
      int.parse(m.group(1)!),
    );
    if (d != null) candidates.add((index: m.start, date: d));
  }

  for (final m in _isoPattern.allMatches(folded)) {
    final d = _validDate(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
    if (d != null) candidates.add((index: m.start, date: d));
  }

  for (final m in _dayMonthYearPattern.allMatches(folded)) {
    final month = _months[m.group(2)!];
    if (month == null) continue;
    final d = _validDate(
      int.parse(m.group(3)!),
      month,
      int.parse(m.group(1)!),
    );
    if (d != null) candidates.add((index: m.start, date: d));
  }

  for (final m in _monthDayYearPattern.allMatches(folded)) {
    final month = _months[m.group(1)!];
    if (month == null) continue;
    final d = _validDate(
      int.parse(m.group(3)!),
      month,
      int.parse(m.group(2)!),
    );
    if (d != null) candidates.add((index: m.start, date: d));
  }

  if (candidates.isEmpty) return null;
  candidates.sort((a, b) => a.index.compareTo(b.index));
  return candidates.first.date;
}

DateTime? _extractDate(List<String> lines, String fullText) {
  for (var i = 0; i < lines.length; i++) {
    final folded = _foldText(lines[i]);
    if (!_hasAnyLabel(folded, _dateLabels)) continue;

    final onLine = _findFirstValidDate(lines[i]);
    if (onLine != null) return onLine;

    if (i + 1 < lines.length) {
      final onNext = _findFirstValidDate(lines[i + 1]);
      if (onNext != null) return onNext;
    }
  }
  return _findFirstValidDate(fullText);
}

// --- Dönem ---

BillingPeriod? _extractPeriod(List<String> tokens) {
  for (final t in tokens) {
    if (t == 'yillik' || t == 'annual' || t == 'annually' || t == 'yearly') {
      return BillingPeriod.yearly;
    }
    if (t == 'haftalik' || t == 'weekly') {
      return BillingPeriod.weekly;
    }
  }
  return null;
}
