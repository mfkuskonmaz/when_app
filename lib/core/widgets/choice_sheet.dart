import 'package:material_ui/material_ui.dart';

/// Tek seçimli alt sayfa. Seçim yapılınca [onSelected] çağrılır ve kapanır.
Future<void> showChoiceSheet<T>(
  BuildContext context, {
  required String Function(BuildContext context) title,
  required Map<T, String> Function(BuildContext context) options,
  required T selected,
  required ValueChanged<T> onSelected,
  required Key Function(T value) keyOf,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                title(context),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final MapEntry(key: value, value: label)
                in options(context).entries)
              ListTile(
                key: keyOf(value),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(label),
                selected: value == selected,
                trailing: value == selected
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () {
                  onSelected(value);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    ),
  );
}
