import '../../logos/domain/brand_catalog.dart';
import '../../logos/domain/text_normalize.dart';
import '../../subscriptions/domain/billing_period.dart';
import '../../subscriptions/domain/subscription.dart';
import 'statement_candidate.dart';

class _StatementService {
  const _StatementService({
    required this.name,
    required this.aliases,
    required this.category,
    required this.website,
    this.variableAmount = false,
  });

  final String name;
  final List<String> aliases;
  final String category;
  final String website;
  final bool variableAmount;
}

/// Banka ekstresi POS/işlem açıklamalarına özel abonelik ve fatura kataloğu.
/// Alışveriş sitelerinde (Amazon, Hepsiburada, Trendyol) yalnızca üyelik
/// ifadeleri (Prime / Premium / Plus) eşleştirilir; sıradan alışverişler elenir.
const List<_StatementService> _statementServices = [
  _StatementService(
    name: 'Netflix',
    aliases: ['netflix', 'netflixcom'],
    category: 'Eğlence',
    website: 'netflix.com',
  ),
  _StatementService(
    name: 'Spotify',
    aliases: ['spotify'],
    category: 'Müzik',
    website: 'spotify.com',
  ),
  _StatementService(
    name: 'YouTube Music',
    aliases: ['youtube music', 'youtubemusic', 'yt music'],
    category: 'Müzik',
    website: 'music.youtube.com',
  ),
  _StatementService(
    name: 'YouTube Premium',
    aliases: [
      'youtube premium',
      'youtubepremium',
      'yt premium',
      'google youtube',
      'youtube',
    ],
    category: 'Eğlence',
    website: 'youtube.com',
  ),
  _StatementService(
    name: 'Amazon Prime',
    aliases: ['amazon prime', 'prime video', 'amzn prime', 'primevideo'],
    category: 'Eğlence',
    website: 'amazon.com.tr',
  ),
  _StatementService(
    name: 'Hepsiburada Premium',
    aliases: ['hepsiburada premium', 'hb premium'],
    category: 'Diğer',
    website: 'hepsiburada.com',
  ),
  _StatementService(
    name: 'Trendyol Plus',
    aliases: ['trendyol plus'],
    category: 'Diğer',
    website: 'trendyol.com',
  ),
  _StatementService(
    name: 'Disney+',
    aliases: ['disney+', 'disney plus', 'disneyplus'],
    category: 'Eğlence',
    website: 'disneyplus.com',
  ),
  _StatementService(
    name: 'Exxen',
    aliases: ['exxen'],
    category: 'Eğlence',
    website: 'exxen.com',
  ),
  _StatementService(
    name: 'BluTV',
    aliases: ['blutv', 'blu tv'],
    category: 'Eğlence',
    website: 'blutv.com',
  ),
  _StatementService(
    name: 'TOD',
    aliases: ['tod tv', 'todtv', 'digiturk tod'],
    category: 'Eğlence',
    website: 'tod.tv',
  ),
  _StatementService(
    name: 'Gain',
    aliases: ['gain tv', 'gaintv', 'gain medya'],
    category: 'Eğlence',
    website: 'gain.tv',
  ),
  _StatementService(
    name: 'Tabii',
    aliases: ['tabii'],
    category: 'Eğlence',
    website: 'tabii.com',
  ),
  _StatementService(
    name: 'ChatGPT',
    aliases: ['chatgpt', 'openai'],
    category: 'Yazılım',
    website: 'openai.com',
  ),
  _StatementService(
    name: 'Claude',
    aliases: ['claude ai', 'claudeai', 'anthropic'],
    category: 'Yazılım',
    website: 'claude.ai',
  ),
  _StatementService(
    name: 'Cursor',
    aliases: ['cursor', 'anysphere'],
    category: 'Yazılım',
    website: 'cursor.com',
  ),
  _StatementService(
    name: 'Google One',
    aliases: ['google one', 'googleone', 'google storage'],
    category: 'Yazılım',
    website: 'one.google.com',
  ),
  _StatementService(
    name: 'Apple Music',
    aliases: ['apple music', 'applemusic'],
    category: 'Müzik',
    website: 'music.apple.com',
  ),
  _StatementService(
    name: 'iCloud',
    aliases: ['icloud', 'apple com bill', 'apple bill', 'itunes'],
    category: 'Yazılım',
    website: 'icloud.com',
  ),
  _StatementService(
    name: 'Microsoft 365',
    aliases: ['microsoft 365', 'office 365', 'msft 365'],
    category: 'Yazılım',
    website: 'microsoft.com',
  ),
  _StatementService(
    name: 'Adobe',
    aliases: ['adobe', 'creative cloud'],
    category: 'Yazılım',
    website: 'adobe.com',
  ),
  _StatementService(
    name: 'Canva',
    aliases: ['canva'],
    category: 'Yazılım',
    website: 'canva.com',
  ),
  _StatementService(
    name: 'GitHub',
    aliases: ['github'],
    category: 'Yazılım',
    website: 'github.com',
  ),
  _StatementService(
    name: 'LinkedIn',
    aliases: ['linkedin'],
    category: 'Yazılım',
    website: 'linkedin.com',
  ),
  // Sabit faturalar
  _StatementService(
    name: 'Türk Telekom',
    aliases: ['turk telekom', 'turktelekom', 'ttnet'],
    category: 'Fatura',
    website: 'turktelekom.com.tr',
  ),
  _StatementService(
    name: 'Turkcell',
    aliases: ['turkcell'],
    category: 'Fatura',
    website: 'turkcell.com.tr',
  ),
  _StatementService(
    name: 'Vodafone',
    aliases: ['vodafone'],
    category: 'Fatura',
    website: 'vodafone.com.tr',
  ),
  _StatementService(
    name: 'Superonline',
    aliases: ['turkcell superonline', 'superonline'],
    category: 'Fatura',
    website: 'superonline.net',
  ),
  // Değişken tutarlı kurum faturaları
  _StatementService(
    name: 'Enerjisa',
    aliases: ['enerjisa'],
    category: 'Fatura',
    website: 'enerjisa.com.tr',
    variableAmount: true,
  ),
  _StatementService(
    name: 'CK Enerji',
    aliases: ['ck enerji', 'ck bogazici', 'ck akdeniz', 'ck camlibel'],
    category: 'Fatura',
    website: 'ckenerji.com.tr',
    variableAmount: true,
  ),
  _StatementService(
    name: 'İSKİ',
    aliases: ['iski'],
    category: 'Fatura',
    website: 'iski.istanbul',
    variableAmount: true,
  ),
  _StatementService(
    name: 'ASKİ',
    aliases: ['aski'],
    category: 'Fatura',
    website: 'aski.gov.tr',
    variableAmount: true,
  ),
  _StatementService(
    name: 'İGDAŞ',
    aliases: ['igdas'],
    category: 'Fatura',
    website: 'igdas.istanbul',
    variableAmount: true,
  ),
  _StatementService(
    name: 'Başkentgaz',
    aliases: ['baskentgaz', 'baskent gaz', 'baskentdogalgaz'],
    category: 'Fatura',
    website: 'baskentdogalgaz.com.tr',
    variableAmount: true,
  ),
];

final RegExp _wordSeparator = RegExp(r'[^\p{L}\p{N}+]+', unicode: true);

final List<({List<String> tokens, int charLen, _StatementService service})>
    _serviceCandidates = _buildServiceCandidates();

final List<({List<String> tokens, int charLen, Brand brand})>
    _brandCandidates = _buildBrandCandidates();

List<({List<String> tokens, int charLen, _StatementService service})>
    _buildServiceCandidates() {
  final list =
      <({List<String> tokens, int charLen, _StatementService service})>[];
  for (final s in _statementServices) {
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

List<({List<String> tokens, int charLen, Brand brand})> _buildBrandCandidates() {
  final list = <({List<String> tokens, int charLen, Brand brand})>[];
  for (final b in brandCatalog) {
    if (b.slug == 'apple') continue;
    for (final label in [b.name, ...b.aliases]) {
      final norm = normalizeName(label);
      if (norm.length < 4) continue;
      final tokens = _tokenize(label);
      if (tokens.isEmpty) continue;
      list.add((tokens: tokens, charLen: norm.length, brand: b));
    }
  }
  list.sort((a, b) {
    final cmp = b.charLen.compareTo(a.charLen);
    return cmp != 0 ? cmp : b.tokens.length.compareTo(a.tokens.length);
  });
  return list;
}

final RegExp _dateAnywherePattern = RegExp(
  r'(?<!\d)(?:\d{1,2}[./-]\d{1,2}[./-]\d{2,4}|\d{4}-\d{1,2}-\d{1,2})(?!\d)',
);
final RegExp _digitLetterBoundary = RegExp(
  r'(?<=\d{2})(?=\p{L})|(?<=\p{L})(?=\d{2})',
  unicode: true,
);

List<String> _tokenize(String s) {
  // PDF tablo sütunları boşluksuz birleşebiliyor:
  // ör. "05.12.2026NETFLIX.COM", "Abonelik229,99".
  final separated = s
      .replaceAll(_dateAnywherePattern, ' ')
      .replaceAll(_digitLetterBoundary, ' ');
  return separated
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
    'ı': 'i', 'İ': 'i',
    'ş': 's', 'Ş': 's',
    'ğ': 'g', 'Ğ': 'g',
    'ü': 'u', 'Ü': 'u',
    'ö': 'o', 'Ö': 'o',
    'ç': 'c', 'Ç': 'c',
  };
  final buf = StringBuffer();
  for (final rune in s.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(fold[ch] ?? ch.toLowerCase());
  }
  return buf.toString();
}

({
  String name,
  String category,
  String? website,
  bool variableAmount,
})? _matchMerchant(List<String> tokens) {
  for (final c in _serviceCandidates) {
    if (_containsTokenSequence(tokens, c.tokens)) {
      return (
        name: c.service.name,
        category: c.service.category,
        website: c.service.website,
        variableAmount: c.service.variableAmount,
      );
    }
  }
  for (final c in _brandCandidates) {
    if (_containsTokenSequence(tokens, c.tokens)) {
      return (
        name: c.brand.name,
        category: 'Diğer',
        website: null,
        variableAmount: false,
      );
    }
  }
  return null;
}

const _refundTokens = {'iade', 'iptal', 'refund', 'reversal', 'chargeback'};

bool _isRefundOrCreditLine(String line, List<String> tokens) {
  if (tokens.any(_refundTokens.contains)) return true;
  // Negatif tutar: "-229,99", "229,99-", "(229,99)" veya alacak işareti "229,99 +" / "229,99 A"
  if (RegExp(r'(?:^|\s)-\s*\d[\d.,]*\b').hasMatch(line)) return true;
  if (RegExp(r'\d[.,]\d{2}\s*[-+]').hasMatch(line)) return true;
  if (RegExp(r'\(\s*\d[\d.,]*\s*\)').hasMatch(line)) return true;
  if (RegExp(r'\d[.,]\d{2}\s*(?:TL|TRY|USD|EUR)?\s+A\s*$').hasMatch(line)) {
    return true;
  }
  return false;
}

final _prefixMoneyPattern = RegExp(
  r'(?<![A-Za-z])(₺|\$|€|TRY|TL|USD|EUR)\s*(\d[\d.,]*)',
  caseSensitive: false,
);

final _suffixMoneyPattern = RegExp(
  r'(\d[\d.,]*)\s*(₺|\$|€|(?:TRY|TL|USD|EUR)(?![A-Za-z]))',
  caseSensitive: false,
);

// Para birimi işareti olmayan ekstre sütun tutarları (kuruşlu: 229,99 / 1.450,75 / 20.00).
final _decimalMoneyPattern = RegExp(
  r'(?<!\d)(\d{1,3}(?:\.\d{3})*,\d{2}|\d{1,3}(?:,\d{3})*\.\d{2}|\d+[.,]\d{2})(?!\d)',
);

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

({double amount, String currency})? _extractLineAmount(String line) {
  final withoutDates = line.replaceAll(_dateAnywherePattern, ' ');

  final marked = <({int end, double amount, String currency})>[];
  for (final m in _prefixMoneyPattern.allMatches(withoutDates)) {
    final currency = _normalizeCurrency(m.group(1)!);
    final amount = _parseMoneyNumber(m.group(2)!);
    if (currency != null && amount != null) {
      marked.add((end: m.end, amount: amount, currency: currency));
    }
  }
  for (final m in _suffixMoneyPattern.allMatches(withoutDates)) {
    final amount = _parseMoneyNumber(m.group(1)!);
    final currency = _normalizeCurrency(m.group(2)!);
    if (currency != null && amount != null) {
      marked.add((end: m.end, amount: amount, currency: currency));
    }
  }
  if (marked.isNotEmpty) {
    // Ekstre satırlarında tutar sütunu sağda yer alır.
    marked.sort((a, b) => a.end.compareTo(b.end));
    final last = marked.last;
    return (amount: last.amount, currency: last.currency);
  }

  final decimals = <({double amount, String currency})>[];
  for (final m in _decimalMoneyPattern.allMatches(withoutDates)) {
    final amount = _parseMoneyNumber(m.group(1)!);
    if (amount != null) {
      decimals.add((amount: amount, currency: 'TRY'));
    }
  }
  if (decimals.isNotEmpty) return decimals.last;
  return null;
}

final _dmyPattern = RegExp(
  r'(?<!\d)(\d{1,2})[./-](\d{1,2})[./-](\d{2,4})(?!\d)',
);
final _isoPattern = RegExp(r'(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)');

DateTime? _extractLineDate(String line) {
  final folded = _foldText(line);
  for (final m in _dmyPattern.allMatches(folded)) {
    final day = int.parse(m.group(1)!);
    final month = int.parse(m.group(2)!);
    var year = int.parse(m.group(3)!);
    if (year < 100) year += 2000;
    final d = _validDate(year, month, day);
    if (d != null) return d;
  }
  for (final m in _isoPattern.allMatches(folded)) {
    final d = _validDate(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
    if (d != null) return d;
  }
  return null;
}

DateTime? _validDate(int year, int month, int day) {
  if (year < 2000 || year > 2100) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final d = DateTime(year, month, day);
  if (d.year != year || d.month != month || d.day != day) return null;
  return d;
}

BillingPeriod _extractLinePeriod(List<String> tokens) {
  for (final t in tokens) {
    if (t == 'yillik' || t == 'annual' || t == 'annually' || t == 'yearly') {
      return BillingPeriod.yearly;
    }
    if (t == 'haftalik' || t == 'weekly') {
      return BillingPeriod.weekly;
    }
  }
  return BillingPeriod.monthly;
}

/// Kredi kartı ekstresi metninden bilinen abonelik ve fatura satırlarını ayıklar.
/// Aynı servis birden fazla kez geçerse en güncel tarihli işlem tutulur.
List<StatementCandidate> parseStatement(
  String text, {
  DateTime? fallbackDate,
}) {
  if (text.trim().isEmpty) return const [];

  final now = fallbackDate ?? DateTime.now();
  final defaultDate = DateTime(now.year, now.month, now.day);
  final lines = text.split(RegExp(r'\r?\n'));
  final byKey = <String, StatementCandidate>{};

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;

    final tokens = _tokenize(line);
    if (tokens.isEmpty) continue;

    final merchant = _matchMerchant(tokens);
    if (merchant == null) continue;
    if (_isRefundOrCreditLine(line, tokens)) continue;

    var money = _extractLineAmount(line);
    var date = _extractLineDate(line);

    // PDF tablo satırlarında sektör/kategori sütunu birden fazla satıra
    // kırıldığında tutar 1–4 satır aşağıda kalabilir. Yeni bir işlem satırı
    // (tarih ya da farklı kurum) başlayana kadar ileri bak.
    var refundedInFollowing = false;
    if (money == null) {
      for (var k = 1; k <= 4 && i + k < lines.length; k++) {
        final nextLine = lines[i + k].trim();
        if (nextLine.isEmpty) continue;
        final nextTokens = _tokenize(nextLine);
        if (_matchMerchant(nextTokens) != null) break;
        // İlk satırda zaten tarih varsa ve sonraki satır yeni bir tarihle
        // başlıyorsa yeni işlem satırına geldik demektir.
        final nextDate = _extractLineDate(nextLine);
        if (date != null && nextDate != null) break;
        if (_isRefundOrCreditLine(nextLine, nextTokens)) {
          refundedInFollowing = true;
          break;
        }
        date ??= nextDate;
        final nextMoney = _extractLineAmount(nextLine);
        if (nextMoney != null) {
          money = nextMoney;
          break;
        }
      }
    }
    if (refundedInFollowing) continue;
    if (date == null && i > 0) {
      final prevLine = lines[i - 1].trim();
      if (_matchMerchant(_tokenize(prevLine)) == null) {
        date = _extractLineDate(prevLine);
      }
    }

    // Değişken fatura değilse ve satırda tutar yoksa bu bir işlem satırı değil
    // (ör. ekstre altbilgisi veya kampanya duyurusu).
    if (money == null && !merchant.variableAmount) continue;

    final candidate = StatementCandidate(
      name: merchant.name,
      amount: merchant.variableAmount ? 0 : money!.amount,
      currency: money?.currency ?? 'TRY',
      date: date ?? defaultDate,
      category: merchant.category,
      website: merchant.website,
      period: _extractLinePeriod(tokens),
      variableAmount: merchant.variableAmount,
      rawLine: line,
    );

    final key = normalizeName(candidate.name);
    final existing = byKey[key];
    if (existing == null || !candidate.date.isBefore(existing.date)) {
      byKey[key] = candidate;
    }
  }

  final result = byKey.values.toList()
    ..sort((a, b) => b.date.compareTo(a.date));
  return result;
}

/// Kullanıcının mevcut abonelikleriyle eşleşen adayları `alreadyExists: true`
/// olarak işaretler; yeni adaylar üstte, mevcutlar altta sıralanır.
List<StatementCandidate> markExistingCandidates(
  List<StatementCandidate> candidates,
  List<Subscription> existing,
) {
  final existingNames = existing.map((s) => normalizeName(s.name)).toSet();
  final marked = candidates
      .map(
        (c) => c.copyWith(
          alreadyExists: existingNames.contains(normalizeName(c.name)),
        ),
      )
      .toList();
  marked.sort((a, b) {
    if (a.alreadyExists != b.alreadyExists) {
      return a.alreadyExists ? 1 : -1;
    }
    return b.date.compareTo(a.date);
  });
  return marked;
}
