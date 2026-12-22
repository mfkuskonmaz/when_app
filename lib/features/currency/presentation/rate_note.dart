import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../data/currency_providers.dart';

/// Toplamın hangi günün kuruyla çevrildiğini ya da kur alınamadığını yazar.
class RateNote extends ConsumerWidget {
  const RateNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(totalsViewProvider);
    final date = view.rateDate;
    final text = date != null
        ? context.l10n.rateNote(formatDate(date))
        : view.failed
            ? context.l10n.rateFailed
            : null;
    if (text == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
