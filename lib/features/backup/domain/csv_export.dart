import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../../subscriptions/domain/subscription.dart';

/// Abonelikleri tablo programlarının açabileceği CSV'ye çevirir.
/// Ondalık ayırıcısı virgül olan dillerde Excel sütunları noktalı virgülle
/// ayırır; baştaki BOM Türkçe harflerin doğru görünmesini sağlar.
Uint8List encodeCsv(List<Subscription> subs, AppLocalizations l10n) {
  final comma = decimalSeparator == ',';
  final separator = comma ? ';' : ',';
  final date = DateFormat('yyyy-MM-dd', 'en');
  String day(DateTime? d) => d == null ? '' : date.format(d);

  final rows = [
    [
      l10n.fieldName,
      l10n.fieldAmount,
      l10n.fieldCurrency,
      l10n.csvPeriod,
      l10n.fieldCategory,
      l10n.fieldStartDate,
      l10n.csvTrialEnd,
      l10n.csvStatus,
    ],
    for (final s in subs)
      [
        s.name,
        s.isVariableAmount
            ? l10n.variableAmount
            : s.amount.toStringAsFixed(2).replaceAll('.', decimalSeparator),
        s.currency,
        l10n.period(s.period),
        l10n.category(s.category),
        day(s.startDate),
        day(s.trialEndDate),
        s.isActive ? l10n.csvActive : l10n.paused,
      ],
  ];
  final text = rows.map((r) => r.map(_cell).join(separator)).join('\r\n');
  return utf8.encode('\uFEFF$text\r\n');
}

String _cell(String value) {
  // Tablo programı "=", "+", "-" ya da "@" ile başlayan adı formül sanmasın.
  final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(value) ? "'$value" : value;
  return '"${safe.replaceAll('"', '""')}"';
}
