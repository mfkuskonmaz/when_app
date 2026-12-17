import '../../logos/domain/text_normalize.dart';
import 'billing_period.dart';
import 'subscription.dart';

/// Tek dokunuşla formu doldurmak için hazır abonelik/fatura şablonu.
/// Tutar kullanıcı tarafından girilir; elektrik/su/doğalgaz faturalarında
/// [isVariableAmount] varsayılan olarak açıktır.
class ServiceTemplate {
  const ServiceTemplate({
    required this.name,
    required this.category,
    this.currency = 'TRY',
    this.period = BillingPeriod.monthly,
    this.website,
    this.isVariableAmount = false,
  });

  final String name;
  final String category;
  final String currency;
  final BillingPeriod period;
  final String? website;
  final bool isVariableAmount;

  /// Avatar önizlemesi için geçici abonelik nesnesi.
  Subscription toPreviewSubscription() {
    return Subscription(
      name: name,
      amount: 0,
      currency: currency,
      period: period,
      startDate: DateTime(2026, 1, 1),
      category: category,
      website: website,
      isVariableAmount: isVariableAmount,
    );
  }
}

const List<ServiceTemplate> serviceTemplates = [
  // Dizi / Film / Eğlence
  ServiceTemplate(
    name: 'Netflix',
    category: 'Eğlence',
    website: 'netflix.com',
  ),
  ServiceTemplate(
    name: 'YouTube Premium',
    category: 'Eğlence',
    website: 'youtube.com',
  ),
  ServiceTemplate(
    name: 'Amazon Prime',
    category: 'Eğlence',
    website: 'amazon.com.tr',
  ),
  ServiceTemplate(
    name: 'Disney+',
    category: 'Eğlence',
    website: 'disneyplus.com',
  ),
  ServiceTemplate(
    name: 'BluTV',
    category: 'Eğlence',
    website: 'blutv.com',
  ),
  ServiceTemplate(
    name: 'Exxen',
    category: 'Eğlence',
    website: 'exxen.com',
  ),
  ServiceTemplate(
    name: 'TOD',
    category: 'Eğlence',
    website: 'tod.tv',
  ),
  ServiceTemplate(
    name: 'Gain',
    category: 'Eğlence',
    website: 'gain.tv',
  ),
  ServiceTemplate(
    name: 'Tabii',
    category: 'Eğlence',
    website: 'tabii.com',
  ),

  // Müzik
  ServiceTemplate(
    name: 'Spotify',
    category: 'Müzik',
    website: 'spotify.com',
  ),
  ServiceTemplate(
    name: 'YouTube Music',
    category: 'Müzik',
    website: 'music.youtube.com',
  ),
  ServiceTemplate(
    name: 'Apple Music',
    category: 'Müzik',
    website: 'music.apple.com',
  ),

  // Yapay Zeka, Bulut & Yazılım
  ServiceTemplate(
    name: 'ChatGPT',
    category: 'Yazılım',
    currency: 'USD',
    website: 'openai.com',
  ),
  ServiceTemplate(
    name: 'Claude',
    category: 'Yazılım',
    currency: 'USD',
    website: 'claude.ai',
  ),
  ServiceTemplate(
    name: 'Google One',
    category: 'Yazılım',
    website: 'one.google.com',
  ),
  ServiceTemplate(
    name: 'iCloud+',
    category: 'Yazılım',
    website: 'icloud.com',
  ),
  ServiceTemplate(
    name: 'Cursor',
    category: 'Yazılım',
    currency: 'USD',
    website: 'cursor.com',
  ),
  ServiceTemplate(
    name: 'GitHub Copilot',
    category: 'Yazılım',
    currency: 'USD',
    website: 'github.com',
  ),
  ServiceTemplate(
    name: 'Notion',
    category: 'Yazılım',
    currency: 'USD',
    website: 'notion.so',
  ),
  ServiceTemplate(
    name: 'Microsoft 365',
    category: 'Yazılım',
    website: 'microsoft.com',
  ),

  // Alışveriş & Oyun
  ServiceTemplate(
    name: 'Hepsiburada Premium',
    category: 'Diğer',
    website: 'hepsiburada.com',
  ),
  ServiceTemplate(
    name: 'Trendyol Plus',
    category: 'Diğer',
    website: 'trendyol.com',
  ),
  ServiceTemplate(
    name: 'PlayStation Plus',
    category: 'Eğlence',
    website: 'playstation.com',
  ),
  ServiceTemplate(
    name: 'Discord Nitro',
    category: 'Eğlence',
    website: 'discord.com',
  ),

  // Telekom & Değişken Faturalar
  ServiceTemplate(
    name: 'Türk Telekom',
    category: 'Fatura',
    website: 'turktelekom.com.tr',
  ),
  ServiceTemplate(
    name: 'Turkcell',
    category: 'Fatura',
    website: 'turkcell.com.tr',
  ),
  ServiceTemplate(
    name: 'Vodafone',
    category: 'Fatura',
    website: 'vodafone.com.tr',
  ),
  ServiceTemplate(
    name: 'Superonline',
    category: 'Fatura',
    website: 'superonline.net',
  ),
  ServiceTemplate(
    name: 'Elektrik Faturası',
    category: 'Fatura',
    isVariableAmount: true,
  ),
  ServiceTemplate(
    name: 'Doğalgaz Faturası',
    category: 'Fatura',
    isVariableAmount: true,
  ),
  ServiceTemplate(
    name: 'Su Faturası',
    category: 'Fatura',
    isVariableAmount: true,
  ),
];

/// Şablonları Türkçe karakter katlamasıyla arama metnine ve kategoriye göre süzer.
List<ServiceTemplate> filterServiceTemplates(
  List<ServiceTemplate> all, {
  String query = '',
  String? category,
}) {
  final q = normalizeName(query);
  return all.where((t) {
    if (category != null && t.category != category) return false;
    if (q.isEmpty) return true;
    return normalizeName(t.name).contains(q) ||
        normalizeName(t.category).contains(q);
  }).toList();
}
