import '../../logos/domain/text_normalize.dart';
import 'billing_period.dart';
import 'subscription.dart';
import 'template_country.dart';

/// Marka taşımayan, adı seçili dile göre yazılan faturalar.
enum GenericBill { electricity, gas, water }

/// Tek dokunuşla formu doldurmak için hazır abonelik/fatura şablonu.
/// Tutar kullanıcı tarafından girilir; elektrik/su/doğalgaz faturalarında
/// [isVariableAmount] varsayılan olarak açıktır.
class ServiceTemplate {
  const ServiceTemplate({
    this.name = '',
    this.bill,
    required this.category,
    this.currency,
    this.period = BillingPeriod.monthly,
    this.website,
    this.isVariableAmount = false,
    this.countries = const {},
  }) : assert(name != '' || bill != null);

  final String name;
  final GenericBill? bill;
  final String category;

  /// Sabit para birimi; null ise ülkeninki kullanılır.
  final String? currency;
  final BillingPeriod period;
  final String? website;
  final bool isVariableAmount;

  /// Servisin sunulduğu ülkeler; boşsa her ülkede gösterilir.
  final Set<TemplateCountry> countries;

  bool isIn(TemplateCountry country) =>
      countries.isEmpty || countries.contains(country);

  /// Adı ve para birimi kesinleşmiş kopya. Servis [country] içinde yoksa
  /// kendi ülkesinin para birimini alır.
  ServiceTemplate resolve({
    required TemplateCountry country,
    required String Function(GenericBill bill) billName,
  }) {
    final b = bill;
    return ServiceTemplate(
      name: b == null ? name : billName(b),
      bill: b,
      category: category,
      currency: currency ??
          (isIn(country) ? country : countries.first).currency,
      period: period,
      website: website,
      isVariableAmount: isVariableAmount,
      countries: countries,
    );
  }

  /// Avatar önizlemesi için geçici abonelik nesnesi.
  Subscription toPreviewSubscription() {
    return Subscription(
      name: name,
      amount: 0,
      currency: currency ?? 'TRY',
      period: period,
      startDate: DateTime(2026, 1, 1),
      category: category,
      website: website,
      isVariableAmount: isVariableAmount,
    );
  }
}

const List<ServiceTemplate> serviceTemplates = [
  // Her ülkede kullanılanlar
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
    website: 'amazon.com',
  ),
  ServiceTemplate(
    name: 'Disney+',
    category: 'Eğlence',
    website: 'disneyplus.com',
  ),
  ServiceTemplate(
    name: 'HBO Max',
    category: 'Eğlence',
    website: 'hbomax.com',
  ),
  ServiceTemplate(
    name: 'Apple TV',
    category: 'Eğlence',
    website: 'tv.apple.com',
  ),
  ServiceTemplate(
    name: 'Crunchyroll',
    category: 'Eğlence',
    website: 'crunchyroll.com',
  ),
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
  ServiceTemplate(
    name: 'Audible',
    category: 'Diğer',
    website: 'audible.com',
  ),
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
    name: 'Microsoft 365',
    category: 'Yazılım',
    website: 'microsoft.com',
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
    name: 'Adobe Creative Cloud',
    category: 'Yazılım',
    website: 'adobe.com',
  ),
  ServiceTemplate(
    name: 'Canva',
    category: 'Yazılım',
    website: 'canva.com',
  ),
  ServiceTemplate(
    name: 'Dropbox',
    category: 'Yazılım',
    website: 'dropbox.com',
  ),
  ServiceTemplate(
    name: 'NordVPN',
    category: 'Yazılım',
    website: 'nordvpn.com',
  ),
  ServiceTemplate(
    name: 'Duolingo',
    category: 'Eğitim',
    website: 'duolingo.com',
  ),
  ServiceTemplate(
    name: 'LinkedIn Premium',
    category: 'Diğer',
    website: 'linkedin.com',
  ),
  ServiceTemplate(
    name: 'PlayStation Plus',
    category: 'Eğlence',
    website: 'playstation.com',
  ),
  ServiceTemplate(
    name: 'Xbox Game Pass',
    category: 'Eğlence',
    website: 'xbox.com',
  ),
  ServiceTemplate(
    name: 'Nintendo Switch Online',
    category: 'Eğlence',
    website: 'nintendo.com',
  ),
  ServiceTemplate(
    name: 'Discord Nitro',
    category: 'Eğlence',
    website: 'discord.com',
  ),

  // Türkiye
  ServiceTemplate(
    name: 'Exxen',
    category: 'Eğlence',
    website: 'exxen.com',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'TOD',
    category: 'Eğlence',
    website: 'tod.tv',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Gain',
    category: 'Eğlence',
    website: 'gain.tv',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Tabii',
    category: 'Eğlence',
    website: 'tabii.com',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Hepsiburada Premium',
    category: 'Diğer',
    website: 'hepsiburada.com',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Trendyol Plus',
    category: 'Diğer',
    website: 'trendyol.com',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Türk Telekom',
    category: 'Fatura',
    website: 'turktelekom.com.tr',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Turkcell',
    category: 'Fatura',
    website: 'turkcell.com.tr',
    countries: {TemplateCountry.tr},
  ),
  ServiceTemplate(
    name: 'Superonline',
    category: 'Fatura',
    website: 'superonline.net',
    countries: {TemplateCountry.tr},
  ),

  // Birden çok ülke
  ServiceTemplate(
    name: 'Paramount+',
    category: 'Eğlence',
    website: 'paramountplus.com',
    countries: {TemplateCountry.us, TemplateCountry.uk, TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'DAZN',
    category: 'Eğlence',
    website: 'dazn.com',
    countries: {TemplateCountry.de, TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Sky',
    category: 'Eğlence',
    website: 'sky.com',
    countries: {TemplateCountry.uk, TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'Vodafone',
    category: 'Fatura',
    website: 'vodafone.com',
    countries: {TemplateCountry.tr, TemplateCountry.uk, TemplateCountry.de, TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Orange',
    category: 'Fatura',
    website: 'orange.com',
    countries: {TemplateCountry.es, TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Basic-Fit',
    category: 'Diğer',
    website: 'basic-fit.com',
    countries: {TemplateCountry.es, TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Uber One',
    category: 'Diğer',
    website: 'uber.com',
    countries: {TemplateCountry.us, TemplateCountry.uk},
  ),

  // ABD
  ServiceTemplate(
    name: 'Hulu',
    category: 'Eğlence',
    website: 'hulu.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Peacock',
    category: 'Eğlence',
    website: 'peacocktv.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'ESPN',
    category: 'Eğlence',
    website: 'espn.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'YouTube TV',
    category: 'Eğlence',
    website: 'tv.youtube.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'SiriusXM',
    category: 'Müzik',
    website: 'siriusxm.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Walmart+',
    category: 'Diğer',
    website: 'walmart.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Costco',
    category: 'Diğer',
    period: BillingPeriod.yearly,
    website: 'costco.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Instacart+',
    category: 'Diğer',
    website: 'instacart.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'DashPass',
    category: 'Diğer',
    website: 'doordash.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'The New York Times',
    category: 'Diğer',
    website: 'nytimes.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Planet Fitness',
    category: 'Diğer',
    website: 'planetfitness.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Verizon',
    category: 'Fatura',
    website: 'verizon.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'AT&T',
    category: 'Fatura',
    website: 'att.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'T-Mobile',
    category: 'Fatura',
    website: 't-mobile.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Xfinity',
    category: 'Fatura',
    website: 'xfinity.com',
    countries: {TemplateCountry.us},
  ),
  ServiceTemplate(
    name: 'Spectrum',
    category: 'Fatura',
    website: 'spectrum.com',
    countries: {TemplateCountry.us},
  ),

  // Birleşik Krallık
  ServiceTemplate(
    name: 'NOW',
    category: 'Eğlence',
    website: 'nowtv.com',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'TV Licence',
    category: 'Fatura',
    period: BillingPeriod.yearly,
    website: 'tvlicensing.co.uk',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'Deliveroo Plus',
    category: 'Diğer',
    website: 'deliveroo.co.uk',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'PureGym',
    category: 'Diğer',
    website: 'puregym.com',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'The Guardian',
    category: 'Diğer',
    website: 'theguardian.com',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'BT',
    category: 'Fatura',
    website: 'bt.com',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'EE',
    category: 'Fatura',
    website: 'ee.co.uk',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'O2',
    category: 'Fatura',
    website: 'o2.co.uk',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'Three',
    category: 'Fatura',
    website: 'three.co.uk',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'Virgin Media',
    category: 'Fatura',
    website: 'virginmedia.com',
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'Octopus Energy',
    category: 'Fatura',
    website: 'octopus.energy',
    isVariableAmount: true,
    countries: {TemplateCountry.uk},
  ),
  ServiceTemplate(
    name: 'British Gas',
    category: 'Fatura',
    website: 'britishgas.co.uk',
    isVariableAmount: true,
    countries: {TemplateCountry.uk},
  ),

  // Almanya
  ServiceTemplate(
    name: 'RTL+',
    category: 'Eğlence',
    website: 'plus.rtl.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'Joyn',
    category: 'Eğlence',
    website: 'joyn.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'WOW',
    category: 'Eğlence',
    website: 'wowtv.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'MagentaTV',
    category: 'Eğlence',
    website: 'telekom.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'Deutschlandticket',
    category: 'Diğer',
    website: 'bahn.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'BahnCard',
    category: 'Diğer',
    period: BillingPeriod.yearly,
    website: 'bahn.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'ADAC',
    category: 'Diğer',
    period: BillingPeriod.yearly,
    website: 'adac.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'McFIT',
    category: 'Diğer',
    website: 'mcfit.com',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'Urban Sports Club',
    category: 'Diğer',
    website: 'urbansportsclub.com',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'DER SPIEGEL',
    category: 'Diğer',
    website: 'spiegel.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'BILDplus',
    category: 'Diğer',
    website: 'bild.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'Telekom',
    category: 'Fatura',
    website: 'telekom.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: 'O2',
    category: 'Fatura',
    website: 'o2online.de',
    countries: {TemplateCountry.de},
  ),
  ServiceTemplate(
    name: '1&1',
    category: 'Fatura',
    website: '1und1.de',
    countries: {TemplateCountry.de},
  ),

  // İspanya
  ServiceTemplate(
    name: 'Movistar Plus+',
    category: 'Eğlence',
    website: 'movistarplus.es',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'SkyShowtime',
    category: 'Eğlence',
    website: 'skyshowtime.com',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Filmin',
    category: 'Eğlence',
    website: 'filmin.es',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Atresplayer',
    category: 'Eğlence',
    website: 'atresplayer.com',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Mitele PLUS',
    category: 'Eğlence',
    website: 'mitele.es',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Glovo Prime',
    category: 'Diğer',
    website: 'glovoapp.com',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'El País',
    category: 'Diğer',
    website: 'elpais.com',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Movistar',
    category: 'Fatura',
    website: 'movistar.es',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Yoigo',
    category: 'Fatura',
    website: 'yoigo.com',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'MásMóvil',
    category: 'Fatura',
    website: 'masmovil.es',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Digi',
    category: 'Fatura',
    website: 'digimobil.es',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Pepephone',
    category: 'Fatura',
    website: 'pepephone.com',
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Endesa',
    category: 'Fatura',
    website: 'endesa.com',
    isVariableAmount: true,
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Iberdrola',
    category: 'Fatura',
    website: 'iberdrola.es',
    isVariableAmount: true,
    countries: {TemplateCountry.es},
  ),
  ServiceTemplate(
    name: 'Naturgy',
    category: 'Fatura',
    website: 'naturgy.es',
    isVariableAmount: true,
    countries: {TemplateCountry.es},
  ),

  // Fransa
  ServiceTemplate(
    name: 'Canal+',
    category: 'Eğlence',
    website: 'canalplus.com',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Ligue 1+',
    category: 'Eğlence',
    website: 'ligue1plus.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'TF1+',
    category: 'Eğlence',
    website: 'tf1.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'M6+',
    category: 'Eğlence',
    website: 'm6.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Molotov',
    category: 'Eğlence',
    website: 'molotov.tv',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Deezer',
    category: 'Müzik',
    website: 'deezer.com',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Navigo',
    category: 'Diğer',
    website: 'iledefrance-mobilites.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Carte Avantage SNCF',
    category: 'Diğer',
    period: BillingPeriod.yearly,
    website: 'sncf-connect.com',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Le Monde',
    category: 'Diğer',
    website: 'lemonde.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: "L'Équipe",
    category: 'Diğer',
    website: 'lequipe.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'SFR',
    category: 'Fatura',
    website: 'sfr.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Bouygues Telecom',
    category: 'Fatura',
    website: 'bouyguestelecom.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Free',
    category: 'Fatura',
    website: 'free.fr',
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'EDF',
    category: 'Fatura',
    website: 'edf.fr',
    isVariableAmount: true,
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'Engie',
    category: 'Fatura',
    website: 'engie.fr',
    isVariableAmount: true,
    countries: {TemplateCountry.fr},
  ),
  ServiceTemplate(
    name: 'TotalEnergies',
    category: 'Fatura',
    website: 'totalenergies.fr',
    isVariableAmount: true,
    countries: {TemplateCountry.fr},
  ),

  // Adı seçili dilde yazılan genel faturalar
  ServiceTemplate(
    bill: GenericBill.electricity,
    category: 'Fatura',
    isVariableAmount: true,
  ),
  ServiceTemplate(
    bill: GenericBill.gas,
    category: 'Fatura',
    isVariableAmount: true,
  ),
  ServiceTemplate(
    bill: GenericBill.water,
    category: 'Fatura',
    isVariableAmount: true,
  ),
];

/// Şablonları harf katlamasıyla arama metnine, kategoriye ve ülkeye göre süzer.
///
/// [country] null ise tüm ülkeler gösterilir. Arama yapılırken ülke süzmez,
/// yalnızca o ülkede olanları öne alır; böylece aranan servis hep bulunur.
List<ServiceTemplate> filterServiceTemplates(
  List<ServiceTemplate> all, {
  String query = '',
  String? category,
  TemplateCountry? country,
  String Function(String category)? categoryLabel,
}) {
  final q = normalizeName(query);
  final matches = all.where((t) {
    if (category != null && t.category != category) return false;
    if (q.isEmpty) return country == null || t.isIn(country);
    final label = categoryLabel?.call(t.category) ?? t.category;
    return normalizeName(t.name).contains(q) ||
        normalizeName(label).contains(q);
  }).toList();
  if (country == null) return matches;
  // Seçili ülkeye özel servisler, her yerde olanlar, diğer ülkeler.
  int rank(ServiceTemplate t) => t.countries.contains(country)
      ? 0
      : t.countries.isEmpty
          ? 1
          : 2;
  return [
    for (var r = 0; r < 3; r++) ...matches.where((t) => rank(t) == r),
  ];
}
