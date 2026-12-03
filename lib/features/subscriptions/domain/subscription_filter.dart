import 'subscription.dart';

/// Aboneliklerde ada göre arama yapar ve istenirse kategoriye göre süzer.
/// Arama büyük/küçük harf ve Türkçe karakter farkını yok sayar
/// ("odeme" ile "Ödeme" eşleşir).
List<Subscription> filterSubscriptions(
    List<Subscription> all, {
      String query = '',
      String? category,
    }) {
  final q = _normalize(query);

  return all.where((s) {
    if (category != null && s.category != category) return false;
    if (q.isEmpty) return true;
    return _normalize(s.name).contains(q);
  }).toList();
}

/// Listedeki kategorileri tekrarsız ve alfabetik döndürür.
List<String> categoriesOf(List<Subscription> all) {
  return all.map((s) => s.category).toSet().toList()..sort();
}

String _normalize(String input) {
  const map = {
    'İ': 'i', 'I': 'i', 'ı': 'i',
    'Ç': 'c', 'ç': 'c',
    'Ğ': 'g', 'ğ': 'g',
    'Ö': 'o', 'ö': 'o',
    'Ş': 's', 'ş': 's',
    'Ü': 'u', 'ü': 'u',
  };
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(map[ch] ?? ch.toLowerCase());
  }
  return buffer.toString().trim();
}