import 'text_normalize.dart';

/// Abonelik adından olası alan adını tahmin eder; tahmin edilemezse null.
String? guessDomain(String name) {
  final n = normalizeName(name);
  return n.isEmpty ? null : '$n.com';
}
