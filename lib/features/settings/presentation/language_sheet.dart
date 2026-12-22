import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/choice_sheet.dart';
import '../../../l10n/l10n.dart';
import '../data/language_providers.dart';

/// Uygulama dilini seçtiren alt sayfa.
Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) {
  return showChoiceSheet<String?>(
    context,
    title: (context) => context.l10n.settingsLanguage,
    options: (context) => {null: context.l10n.systemLanguage, ...appLanguages},
    selected: ref.read(languageProvider),
    onSelected: ref.read(languageProvider.notifier).set,
    keyOf: (code) => Key('language-${code ?? 'system'}'),
  );
}
