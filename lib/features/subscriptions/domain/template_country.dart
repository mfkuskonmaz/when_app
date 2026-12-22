/// Hazır şablonların süzüldüğü ülkeler ve para birimleri.
enum TemplateCountry {
  tr('TRY'),
  us('USD'),
  uk('GBP'),
  de('EUR'),
  es('EUR'),
  fr('EUR');

  const TemplateCountry(this.currency);

  final String currency;
}

/// Dilin ülkesi. İngilizcede cihazın bölgesi GB ise Birleşik Krallık seçilir.
TemplateCountry countryFor(String languageCode, {String? deviceCountry}) =>
    switch (languageCode) {
      'tr' => TemplateCountry.tr,
      'de' => TemplateCountry.de,
      'es' => TemplateCountry.es,
      'fr' => TemplateCountry.fr,
      _ => deviceCountry == 'GB' ? TemplateCountry.uk : TemplateCountry.us,
    };
