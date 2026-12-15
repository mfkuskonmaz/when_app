import 'package:material_ui/material_ui.dart';

import 'text_normalize.dart';

/// Gömülü (Simple Icons) marka: logo beyaz çizilir, kutu `color` ile boyanır.
class Brand {
  const Brand({
    required this.slug,
    required this.name,
    required this.aliases,
    required this.color,
  });

  final String slug;
  final String name;
  final List<String> aliases;
  final Color color;

  String get asset => 'assets/logos/$slug.svg';
}

const List<Brand> brandCatalog = [
  Brand(
    slug: 'netflix',
    name: 'Netflix',
    aliases: [],
    color: Color(0xFFE50914),
  ),
  Brand(
    slug: 'spotify',
    name: 'Spotify',
    aliases: [],
    color: Color(0xFF1ED760),
  ),
  Brand(
    slug: 'youtube',
    name: 'YouTube',
    aliases: [],
    color: Color(0xFFFF0000),
  ),
  Brand(
    slug: 'youtubemusic',
    name: 'YouTube Music',
    aliases: ['yt music'],
    color: Color(0xFFFF0000),
  ),
  Brand(slug: 'icloud', name: 'iCloud', aliases: [], color: Color(0xFF3693F3)),
  Brand(
    slug: 'applemusic',
    name: 'Apple Music',
    aliases: [],
    color: Color(0xFFFA243C),
  ),
  Brand(
    slug: 'appletv',
    name: 'Apple TV',
    aliases: ['apple tv+'],
    color: Color(0xFF000000),
  ),
  Brand(slug: 'apple', name: 'Apple', aliases: [], color: Color(0xFF000000)),
  Brand(
    slug: 'applearcade',
    name: 'Apple Arcade',
    aliases: [],
    color: Color(0xFF000000),
  ),
  Brand(slug: 'deezer', name: 'Deezer', aliases: [], color: Color(0xFFA238FF)),
  Brand(slug: 'tidal', name: 'TIDAL', aliases: [], color: Color(0xFF000000)),
  Brand(
    slug: 'soundcloud',
    name: 'SoundCloud',
    aliases: [],
    color: Color(0xFFFF5500),
  ),
  Brand(slug: 'twitch', name: 'Twitch', aliases: [], color: Color(0xFF9146FF)),
  Brand(
    slug: 'discord',
    name: 'Discord',
    aliases: [],
    color: Color(0xFF5865F2),
  ),
  Brand(
    slug: 'playstation',
    name: 'PlayStation',
    aliases: ['ps plus', 'psn'],
    color: Color(0xFF0070D1),
  ),
  Brand(slug: 'steam', name: 'Steam', aliases: [], color: Color(0xFF000000)),
  Brand(
    slug: 'epicgames',
    name: 'Epic Games',
    aliases: [],
    color: Color(0xFF313131),
  ),
  Brand(
    slug: 'dropbox',
    name: 'Dropbox',
    aliases: [],
    color: Color(0xFF0061FF),
  ),
  Brand(slug: 'notion', name: 'Notion', aliases: [], color: Color(0xFF000000)),
  Brand(slug: 'figma', name: 'Figma', aliases: [], color: Color(0xFFF24E1E)),
  Brand(
    slug: 'duolingo',
    name: 'Duolingo',
    aliases: [],
    color: Color(0xFF58CC02),
  ),
  Brand(slug: 'x', name: 'X', aliases: ['twitter'], color: Color(0xFF000000)),
  Brand(
    slug: 'telegram',
    name: 'Telegram',
    aliases: [],
    color: Color(0xFF26A5E4),
  ),
  Brand(
    slug: 'whatsapp',
    name: 'WhatsApp',
    aliases: [],
    color: Color(0xFF25D366),
  ),
  Brand(slug: 'medium', name: 'Medium', aliases: [], color: Color(0xFF000000)),
  Brand(
    slug: 'patreon',
    name: 'Patreon',
    aliases: [],
    color: Color(0xFF000000),
  ),
  Brand(slug: 'github', name: 'GitHub', aliases: [], color: Color(0xFF181717)),
  Brand(
    slug: 'githubcopilot',
    name: 'GitHub Copilot',
    aliases: [],
    color: Color(0xFF000000),
  ),
  Brand(
    slug: 'proton',
    name: 'Proton',
    aliases: ['proton drive'],
    color: Color(0xFF6D4AFF),
  ),
  Brand(
    slug: 'protonvpn',
    name: 'Proton VPN',
    aliases: [],
    color: Color(0xFF66DEB1),
  ),
  Brand(
    slug: 'protonmail',
    name: 'Proton Mail',
    aliases: [],
    color: Color(0xFF6D4AFF),
  ),
  Brand(
    slug: 'nordvpn',
    name: 'NordVPN',
    aliases: [],
    color: Color(0xFF4687FF),
  ),
  Brand(
    slug: 'expressvpn',
    name: 'ExpressVPN',
    aliases: [],
    color: Color(0xFFDA3940),
  ),
  Brand(
    slug: 'surfshark',
    name: 'Surfshark',
    aliases: [],
    color: Color(0xFF1EBFBF),
  ),
  Brand(slug: 'udemy', name: 'Udemy', aliases: [], color: Color(0xFFA435F0)),
  Brand(
    slug: 'coursera',
    name: 'Coursera',
    aliases: [],
    color: Color(0xFF0056D2),
  ),
  Brand(
    slug: 'audible',
    name: 'Audible',
    aliases: [],
    color: Color(0xFFF8991C),
  ),
  Brand(
    slug: 'crunchyroll',
    name: 'Crunchyroll',
    aliases: [],
    color: Color(0xFFFF5E00),
  ),
  Brand(slug: 'hbomax', name: 'HBO Max', aliases: [], color: Color(0xFF000000)),
  Brand(
    slug: 'paramountplus',
    name: 'Paramount+',
    aliases: [],
    color: Color(0xFF0064FF),
  ),
  Brand(slug: 'mubi', name: 'MUBI', aliases: [], color: Color(0xFF000000)),
  // 'google one' için ayrı logo yok; Drive logosu yerine kullanılır.
  Brand(
    slug: 'googledrive',
    name: 'Google Drive',
    aliases: ['google one'],
    color: Color(0xFF4285F4),
  ),
  Brand(
    slug: 'googlegemini',
    name: 'Google Gemini',
    aliases: [],
    color: Color(0xFF8E75B2),
  ),
  Brand(slug: 'claude', name: 'Claude', aliases: [], color: Color(0xFFD97757)),
  Brand(
    slug: 'anthropic',
    name: 'Anthropic',
    aliases: [],
    color: Color(0xFF191919),
  ),
  Brand(
    slug: 'perplexity',
    name: 'Perplexity',
    aliases: [],
    color: Color(0xFF1FB8CD),
  ),
  Brand(slug: 'zoom', name: 'Zoom', aliases: [], color: Color(0xFF0B5CFF)),
  Brand(
    slug: 'evernote',
    name: 'Evernote',
    aliases: [],
    color: Color(0xFF00A82D),
  ),
  Brand(
    slug: 'todoist',
    name: 'Todoist',
    aliases: [],
    color: Color(0xFFE44332),
  ),
  Brand(
    slug: '1password',
    name: '1Password',
    aliases: [],
    color: Color(0xFF145FE4),
  ),
  Brand(
    slug: 'bitwarden',
    name: 'Bitwarden',
    aliases: [],
    color: Color(0xFF175DDC),
  ),
  Brand(
    slug: 'lastpass',
    name: 'LastPass',
    aliases: [],
    color: Color(0xFFD32D27),
  ),
  Brand(slug: 'trello', name: 'Trello', aliases: [], color: Color(0xFF0052CC)),
  Brand(slug: 'asana', name: 'Asana', aliases: [], color: Color(0xFFF06A6A)),
  Brand(
    slug: 'obsidian',
    name: 'Obsidian',
    aliases: [],
    color: Color(0xFF7C3AED),
  ),
  Brand(slug: 'plex', name: 'Plex', aliases: [], color: Color(0xFFEBAF00)),
  Brand(slug: 'strava', name: 'Strava', aliases: [], color: Color(0xFFFC4C02)),
  Brand(
    slug: 'substack',
    name: 'Substack',
    aliases: [],
    color: Color(0xFFFF6719),
  ),
];

final List<MapEntry<String, Brand>> _keys = [
  for (final b in brandCatalog) ...[
    MapEntry(normalizeName(b.name), b),
    MapEntry(b.slug, b),
    for (final a in b.aliases) MapEntry(normalizeName(a), b),
  ],
];

final Map<String, Brand> _byKey = {for (final e in _keys) e.key: e.value};

final RegExp _wordSeparator = RegExp(r'[^\p{L}\p{N}+]+', unicode: true);

/// Önce tam eşleşme; yoksa adın baştaki tam kelimeleri (en uzun öbek önce) bir
/// marka adı/takma adıyla eşleşirse o marka. Kelime sınırı sayesinde
/// "Steamboat" gibi adlar eşleşmez. Eşleşme yoksa null.
Brand? matchBrand(String subscriptionName) {
  final whole = normalizeName(subscriptionName);
  if (whole.isEmpty) return null;
  final exact = _byKey[whole];
  if (exact != null) return exact;
  final words = subscriptionName
      .split(_wordSeparator)
      .where((w) => w.isNotEmpty)
      .toList();
  for (var k = words.length - 1; k >= 1; k--) {
    final brand = _byKey[normalizeName(words.take(k).join(' '))];
    if (brand != null) return brand;
  }
  return null;
}
