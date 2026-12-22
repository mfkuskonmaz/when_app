import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/animated_money.dart';
import '../../domain/home_summary.dart';

/// Aylık toplamı öne çıkaran sayfa başı. Her para birimi ayrı satırdadır.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = summary.nextInDays;
    final trials = summary.trialCount;
    final subtitle = '${summary.activeCount} aktif abonelik'
        '${trials == 0 ? '' : ' · $trials denemede'}'
        '${next == null ? '' : ' · Sıradaki: ${daysLeftLabel(next)}'}';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aylık toplam',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          for (final e in summary.monthlyTotals.entries)
            _AmountLine(amount: e.value, currency: e.key),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Tek para biriminin tutar satırı.
class _AmountLine extends StatelessWidget {
  const _AmountLine({required this.amount, required this.currency});

  final double amount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: AnimatedMoney(
        value: amount,
        currency: currency,
        style: Theme.of(context).textTheme.displaySmall,
      ),
    );
  }
}
