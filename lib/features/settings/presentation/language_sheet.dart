import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../data/language_providers.dart';

/// Uygulama dilini seçtiren alt sayfa.
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final selected = ref.watch(languageProvider);
    final options = <String?, String>{null: l10n.systemLanguage, ...appLanguages};

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.settingsLanguage,
                style: theme.textTheme.titleLarge,
              ),
            ),
            for (final MapEntry(key: code, value: name) in options.entries)
              ListTile(
                key: Key('language-${code ?? 'system'}'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(name),
                selected: code == selected,
                trailing:
                    code == selected ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  ref.read(languageProvider.notifier).set(code);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
