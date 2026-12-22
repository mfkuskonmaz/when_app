final RegExp _alnum = RegExp(r'^[a-z0-9]$');

/// Abonelik adını eşleştirme için sadeleştirir: küçük harf, aksan katlama,
/// `+` → `plus`, harf/rakam dışındaki her şey silinir.
String normalizeName(String s) {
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
    'ß': 'ss',
    'ñ': 'n',
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ô': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u',
    'œ': 'oe',
  };
  final buf = StringBuffer();
  for (final rune in s.runes) {
    final ch = String.fromCharCode(rune);
    final c = fold[ch] ?? fold[ch.toLowerCase()] ?? ch.toLowerCase();
    if (c == '+') {
      buf.write('plus');
    } else if (_alnum.hasMatch(c)) {
      buf.write(c);
    }
  }
  return buf.toString();
}
