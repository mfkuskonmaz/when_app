enum ServiceKind { platform, fixedBill, variableBill }

class KnownService {
  const KnownService({
    required this.name,
    required this.aliases,
    required this.category,
    required this.website,
    required this.kind,
  });

  final String name;
  final List<String> aliases;
  final String category;
  final String website;
  final ServiceKind kind;
}

/// OCR taramasında ad, kategori, web sitesi ve değişkenlik tahmini için
/// kullanılan bilinen servis ve kurum listesi.
const List<KnownService> knownServices = [
  // Online platformlar
  KnownService(
    name: 'Netflix',
    aliases: [],
    category: 'Eğlence',
    website: 'netflix.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Spotify',
    aliases: [],
    category: 'Müzik',
    website: 'spotify.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'YouTube Premium',
    aliases: ['youtube'],
    category: 'Eğlence',
    website: 'youtube.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Amazon Prime',
    aliases: ['prime video', 'amazon'],
    category: 'Eğlence',
    website: 'amazon.com.tr',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Hepsiburada Premium',
    aliases: ['hepsiburada'],
    category: 'Diğer',
    website: 'hepsiburada.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Trendyol',
    aliases: ['trendyol plus'],
    category: 'Diğer',
    website: 'trendyol.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Disney+',
    aliases: ['disney plus', 'disney'],
    category: 'Eğlence',
    website: 'disneyplus.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Exxen',
    aliases: [],
    category: 'Eğlence',
    website: 'exxen.com',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'TOD',
    aliases: ['tod tv'],
    category: 'Eğlence',
    website: 'tod.tv',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Gain',
    aliases: ['gain tv'],
    category: 'Eğlence',
    website: 'gain.tv',
    kind: ServiceKind.platform,
  ),
  KnownService(
    name: 'Tabii',
    aliases: [],
    category: 'Eğlence',
    website: 'tabii.com',
    kind: ServiceKind.platform,
  ),

  // Sabit faturalar (internet, telefon)
  KnownService(
    name: 'Türk Telekom',
    aliases: ['turktelekom', 'ttnet'],
    category: 'Fatura',
    website: 'turktelekom.com.tr',
    kind: ServiceKind.fixedBill,
  ),
  KnownService(
    name: 'Turkcell',
    aliases: [],
    category: 'Fatura',
    website: 'turkcell.com.tr',
    kind: ServiceKind.fixedBill,
  ),
  KnownService(
    name: 'Vodafone',
    aliases: [],
    category: 'Fatura',
    website: 'vodafone.com.tr',
    kind: ServiceKind.fixedBill,
  ),
  KnownService(
    name: 'Superonline',
    aliases: ['turkcell superonline'],
    category: 'Fatura',
    website: 'superonline.net',
    kind: ServiceKind.fixedBill,
  ),

  // Değişken tutarlı kurum faturaları (elektrik, su, doğalgaz)
  KnownService(
    name: 'Enerjisa',
    aliases: [],
    category: 'Fatura',
    website: 'enerjisa.com.tr',
    kind: ServiceKind.variableBill,
  ),
  KnownService(
    name: 'CK Enerji',
    aliases: ['ck bogazici', 'ck akdeniz', 'ck camlibel'],
    category: 'Fatura',
    website: 'ckenerji.com.tr',
    kind: ServiceKind.variableBill,
  ),
  KnownService(
    name: 'İSKİ',
    aliases: ['iski'],
    category: 'Fatura',
    website: 'iski.istanbul',
    kind: ServiceKind.variableBill,
  ),
  KnownService(
    name: 'ASKİ',
    aliases: ['aski'],
    category: 'Fatura',
    website: 'aski.gov.tr',
    kind: ServiceKind.variableBill,
  ),
  KnownService(
    name: 'İGDAŞ',
    aliases: ['igdas'],
    category: 'Fatura',
    website: 'igdas.istanbul',
    kind: ServiceKind.variableBill,
  ),
  KnownService(
    name: 'Başkentgaz',
    aliases: ['baskent gaz', 'baskentdogalgaz'],
    category: 'Fatura',
    website: 'baskentdogalgaz.com.tr',
    kind: ServiceKind.variableBill,
  ),
];
