import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../subscriptions/domain/template_country.dart';
import 'settings_providers.dart';

/// Seçilebilen diller; adlar her zaman kendi dilinde yazılır.
const appLanguages = {
  'tr': 'Türkçe',
  'en': 'English',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
};

/// Kullanıcının seçtiği dil kodu; null ise sistem dili izlenir.
class LanguageNotifier extends Notifier<String?> {
  static const _key = 'language';

  @override
  String? build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return appLanguages.containsKey(saved) ? saved : null;
  }

  Future<void> set(String? code) async {
    state = code;
    final prefs = ref.read(sharedPreferencesProvider);
    if (code == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, code);
    }
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, String?>(LanguageNotifier.new);

/// Cihazın dil tercihleri. Sistem dili değişince [refresh] çağrılır.
class SystemLocalesNotifier extends Notifier<List<Locale>> {
  @override
  List<Locale> build() => PlatformDispatcher.instance.locales;

  void refresh(List<Locale>? locales) =>
      state = locales ?? PlatformDispatcher.instance.locales;
}

final systemLocalesProvider =
    NotifierProvider<SystemLocalesNotifier, List<Locale>>(
  SystemLocalesNotifier.new,
);

/// Desteklenen ilk sistem dili; hiçbiri desteklenmiyorsa İngilizce.
String resolveLanguage(String? selected, List<Locale> system) {
  if (selected != null) return selected;
  for (final locale in system) {
    if (appLanguages.containsKey(locale.languageCode)) {
      return locale.languageCode;
    }
  }
  return 'en';
}

/// Etkin dil. Tarih ve para biçimleri de aynı dili kullansın diye intl'in
/// varsayılan dilini de ayarlar.
final appLocaleProvider = Provider<Locale>((ref) {
  final code = resolveLanguage(
    ref.watch(languageProvider),
    ref.watch(systemLocalesProvider),
  );
  Intl.defaultLocale = code;
  return Locale(code);
});

/// Etkin dilin ülkesi; şablonların ilk filtresi ve varsayılan para birimi.
final homeCountryProvider = Provider<TemplateCountry>((ref) {
  final system = ref.watch(systemLocalesProvider);
  return countryFor(
    ref.watch(appLocaleProvider).languageCode,
    deviceCountry: system.isEmpty ? null : system.first.countryCode,
  );
});
