import '../../../core/widgets/app_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/today_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/domain/price_change.dart';
import '../domain/spending_stats.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}
class _StatsPageState extends ConsumerState<StatsPage> {
String? _selectedCurrency;

@override
    Widget build(BuildContext context) {
  final subscriptions = ref.watch(subscriptionsProvider);

  return Scaffold(
      appBar: AppBar(
        title: const Text('Özet'),
        automaticallyImplyLeading: false,
      ),
      body: subscriptions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error,stack) => Center(child: Text('Bir hata olustu: $error')),
      data: (all) {
        final active = all.where((s) => s.isActive).toList();
        final currencies = active
            .where((s) => !s.isVariableAmount)
            .map((s) => s.currency)
            .toSet()
            .toList()
          ..sort();
        if (active.isEmpty || currencies.isEmpty) {
          return const Center(
            child: Text('Özet için önce bir abonelik ekle'),
          );
        }
        final currency = currencies.contains(_selectedCurrency)
            ? _selectedCurrency!
            : currencies.first;

        return _StatsContent(
          currencies: currencies,
          currency: currency,
          summary: summarize(active, currency, now: ref.watch(todayProvider)),
          onCurrencyChanged: (value) =>
              setState(() => _selectedCurrency = value),
        );
      },
      ),
  );
}
}

class _StatsContent extends StatelessWidget {
const _StatsContent({
required this.currencies,
required this.currency,
required this.summary,
required this.onCurrencyChanged,
});

final List<String> currencies;
final String currency;
final SpendingSummary summary;
final ValueChanged<String> onCurrencyChanged;

@override
Widget build(BuildContext context) {
final theme = Theme.of(context);

final entries = summary.byCategory.entries.toList()
..sort((a, b) => b.value.compareTo(a.value));

// Dilimler A paletinden sırayla renklenir.
Color colorAt(int i) => chartPalette[i % chartPalette.length];

  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      if (currencies.length > 1) ...[
        SegmentedButton<String>(
          segments: [
            for (final c in currencies) ButtonSegment(value: c, label: Text(c)),
          ],
          selected: {currency},
          onSelectionChanged: (selection) =>
              onCurrencyChanged(selection.first),
        ),
        const SizedBox(height: 16),
      ],
      Row(
        children: [
          Expanded(
            child: _SummaryCard(
              title: 'Aylık',
              value: formatMoney(summary.monthlyTotal, currency),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              title: 'Yıllık',
              value: formatMoney(summary.yearlyTotal, currency),
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        '${summary.count} aktif abonelik'
        '${summary.trialCount == 0 ? '' : ' · ${summary.trialCount} denemede'}'
        '${summary.variableCount == 0 ? '' : ' · ${summary.variableCount} değişken'}',
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: 24),
      if (entries.isEmpty)
        AppCard(
          child: Text(
            'Bu para birimindeki abonelikler deneme sürecinde. '
            'Deneme bitince ödemeler burada görünür.',
            style: theme.textTheme.bodyMedium,
          ),
        )
      else ...[
      Text(
        'Kategoriye göre aylık dağılım',
        style: theme.textTheme.titleMedium,
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 220,
        child: PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 48,
            sections: [
              for (var i = 0; i < entries.length; i++)
                PieChartSectionData(
                  value: entries[i].value,
                  color: colorAt(i),
                  radius: 56,
                  title:
                  '${(entries[i].value / summary.monthlyTotal * 100).round()}%',
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      for (var i = 0; i < entries.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: colorAt(i),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(entries[i].key)),
                Text(
                  formatMoney(entries[i].value, currency),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ],
      const SizedBox(height: 16),
      const _PriceChangesSection(),
      const SizedBox(height: 16),
      Text(
        'Haftalık ve yıllık abonelikler aylık karşılığına çevrilerek hesaplanır. '
            'Yıl 52 hafta kabul edilir.',
        style: theme.textTheme.bodySmall,
      ),
    ],
  );
}
}
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: theme.textTheme.titleLarge),
          ),
        ],
      ),
    );
  }
}


/// Son 12 ayda tutarı değişen aboneliklerin zam/indirim özeti.
class _PriceChangesSection extends ConsumerWidget {
  const _PriceChangesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subs = ref.watch(subscriptionsProvider).asData?.value ?? const [];
    final changes = ref.watch(priceChangesProvider).asData?.value ?? const [];
    final today = ref.watch(todayProvider);
    final since = today.subtract(const Duration(days: 365));

    final rows = <({String name, String currency, double first, double last, double percent})>[];
    for (final s in subs.where((s) => s.isActive && !s.isVariableAmount)) {
      final own = sortedChanges(
        changes.where((c) => c.subscriptionId == s.id).toList(),
        since: since,
      );
      final percent = totalChangePercent(own);
      if (percent == null) continue;
      rows.add((
        name: s.name,
        currency: s.currency,
        first: own.first.oldAmount,
        last: own.last.newAmount,
        percent: percent,
      ));
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    rows.sort((a, b) => b.percent.compareTo(a.percent));

    final theme = Theme.of(context);
    return Column(
      key: const Key('price-changes-section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Son 12 ayda fiyat değişimleri',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name, style: theme.textTheme.titleSmall),
                        Text(
                          '${formatMoney(r.first, r.currency)} → '
                          '${formatMoney(r.last, r.currency)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    percentChangeLabel(r.percent),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: r.percent > 0
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
