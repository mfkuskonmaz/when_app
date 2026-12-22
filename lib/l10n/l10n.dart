import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../features/subscriptions/domain/billing_period.dart';
import '../features/subscriptions/domain/payment_group.dart';
import '../features/subscriptions/domain/template_country.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Uygulamanın etkin dil kodu. appLocaleProvider tarafından belirlenir;
/// bildirim gibi BuildContext'i olmayan kodlar da aynı dili kullanır.
String get currentLanguage => Intl.defaultLocale ?? 'tr';

AppLocalizations get currentL10n =>
    lookupAppLocalizations(Locale(currentLanguage));

extension L10nContext on BuildContext {
  /// Dil değişince widget'ın yeniden çizilmesini de sağlar.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? currentL10n;
}

extension L10nLabels on AppLocalizations {
  String period(BillingPeriod p) => switch (p) {
        BillingPeriod.weekly => periodWeekly,
        BillingPeriod.monthly => periodMonthly,
        BillingPeriod.yearly => periodYearly,
      };

  String group(PaymentGroup g) => switch (g) {
        PaymentGroup.thisWeek => groupThisWeek,
        PaymentGroup.thisMonth => groupThisMonth,
        PaymentGroup.later => groupLater,
      };

  /// Kategoriler veritabanında Türkçe anahtarla durur, burada çevrilir.
  String category(String key) => switch (key) {
        'Eğlence' => catEntertainment,
        'Müzik' => catMusic,
        'Yazılım' => catSoftware,
        'Fatura' => catBills,
        'Eğitim' => catEducation,
        'Diğer' => catOther,
        _ => key,
      };

  String countryName(TemplateCountry c) => switch (c) {
        TemplateCountry.tr => countryTr,
        TemplateCountry.us => countryUs,
        TemplateCountry.uk => countryUk,
        TemplateCountry.de => countryDe,
        TemplateCountry.es => countryEs,
        TemplateCountry.fr => countryFr,
      };
}
