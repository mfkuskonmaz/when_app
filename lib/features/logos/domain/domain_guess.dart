import 'text_normalize.dart';

/// Abonelik adından olası alan adını tahmin eder; tahmin edilemezse null.
String? guessDomain(String name) {
  final n = normalizeName(name);
  return n.isEmpty ? null : '$n.com';
}

final _hostPattern = RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$');

/// Kullanıcının yazdığı adresten (ör. `https://Servis.io/plan`) yalın alan
/// adını çıkarır. Geçerli bir alan adı değilse null döner.
String? cleanDomain(String input) {
  var s = input.trim().toLowerCase();
  if (s.isEmpty) return null;
  final scheme = s.indexOf('://');
  if (scheme >= 0) s = s.substring(scheme + 3);
  s = s.split(RegExp(r'[/?#]')).first;
  final at = s.lastIndexOf('@');
  if (at >= 0) s = s.substring(at + 1);
  s = s.split(':').first;
  return _hostPattern.hasMatch(s) ? s : null;
}
