import '../../../app/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/today_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/domain/price_change.dart';
import '../domain/spending_stats.dart';
import 'category_colors.dart';
import '../../../l10n/l10n.dart';
import '../../currency/data/currency_providers.dart';
import '../../currency/presentation/rate_note.dart';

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
        title: Text(context.l10n.navStats),
        automaticallyImplyLeading: false,
      ),
      body: subscriptions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error,stack) => Center(child: Text(context.l10n.genericError('$error'))),
      data: (all) {
        final active = all.where((s) => s.isActive).toList();
        final currencies = active
            .where((s) => !s.isVariableAmount)
            .map((s) => s.currency)
            .toSet()
            .toList()
          ..sort();
        if (active.isEmpty || currencies.isEmpty) {
          return Center(
            child: Text(context.l10n.statsEmpty),
          );
        }
        // Tek birimde toplam açıksa ilk seçenek hepsinin toplamıdır (null).
        final converted = ref.watch(totalsViewProvider).converted;
        final selected = currencies.contains(_selectedCurrency)
            ? _selectedCurrency
            : converted == null
                ? currencies.first
                : null;
        final currency = selected ?? ref.watch(totalCurrencyProvider)!;

        return _StatsContent(
          options: [if (converted != null) null, ...currencies],
          selected: selected,
          currency: currency,
          summary: summarize(
            selected == null ? converted! : active,
            currency,
            now: ref.watch(todayProvider),
          ),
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
required this.options,
required this.selected,
required this.currency,
required this.summary,
required this.onCurrencyChanged,
});

/// Seçilebilen birimler; null, tek birime çevrilmiş toplamdır.
final List<String?> options;
final String? selected;
final String currency;
final SpendingSummary summary;
final ValueChanged<String?> onCurrencyChanged;

@override
Widget build(BuildContext context) {
final theme = Theme.of(context);

final entries = summary.byCategory.entries.toList()
..sort((a, b) => b.value.compareTo(a.value));

final muted = theme.colorScheme.onSurfaceVariant;
Color colorAt(int i) => categoryColor(entries[i].key, theme.brightness);
String shareAt(int i) {
  final share = entries[i].value / summary.monthlyTotal * 100;
  return share < 1 ? '<${formatPercent(1)}' : formatPercent(share.round());
}

  return ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: [
      if (options.length > 1) ...[
        SegmentedButton<String?>(
          showSelectedIcon: false,
          segments: [
            for (final c in options)
              ButtonSegment(
                value: c,
                label: Text(c ?? context.l10n.all),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (selection) =>
              onCurrencyChanged(selection.first),
        ),
        const SizedBox(height: 16),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.monthlySpending,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatMoney(summary.monthlyTotal, currency),
                style: theme.textTheme.displaySmall,
              ),
            ),
            if (selected == null) const RateNote(),
            const SizedBox(height: 4),
            Text(
              context.l10n.yearlyAmount(
                formatMoney(summary.yearlyTotal, currency),
              ),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              [
                context.l10n.activeCount(summary.count),
                if (summary.trialCount > 0)
                  context.l10n.inTrialCount(summary.trialCount),
                if (summary.variableCount > 0)
                  context.l10n.variableCount(summary.variableCount),
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      if (entries.isEmpty)
        AppCard(
          child: Text(
            context.l10n.statsAllInTrial,
            style: theme.textTheme.bodyMedium,
          ),
        )
      else ...[
      Text(
        context.l10n.statsByCategory,
        style: theme.textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      AppCard(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Column(
          children: [
            ExcludeSemantics(
              child: SizedBox(
                height: 184,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        startDegreeOffset: -90,
                        sectionsSpace: entries.length > 1 ? 3 : 0,
                        centerSpaceRadius: 64,
                        sections: [
                          for (var i = 0; i < entries.length; i++)
                            PieChartSectionData(
                              value: entries[i].value,
                              color: colorAt(i),
                              radius: 24,
                              showTitle: false,
                            ),
                        ],
                      ),
                    ),
                    // En büyük kategori halkanın ortasında yazar.
                    SizedBox(
                      width: 104,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          children: [
                            Text(
                              shareAt(0),
                              style: theme.textTheme.headlineMedium,
                            ),
                            Text(
                              context.l10n.category(entries.first.key),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colorAt(i),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(context.l10n.category(entries[i].key))),
                    Text(
                      shareAt(i),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatMoney(entries[i].value, currency),
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      ],
      const SizedBox(height: 16),
      const _PriceChangesSection(),
      const SizedBox(height: 16),
      Text(
        context.l10n.statsFootnote,
        style: theme.textTheme.bodySmall,
      ),
    ],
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
          context.l10n.statsPriceChanges,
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
                          : context.appColors.positive,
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
