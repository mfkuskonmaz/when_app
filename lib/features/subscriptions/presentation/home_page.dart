import 'package:animations/animations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/today_provider.dart';
import '../../../core/utils/dates.dart';
import '../data/providers.dart';
import '../domain/home_summary.dart';
import '../domain/payment_group.dart';
import '../domain/payment_schedule.dart';
import '../domain/subscription_filter.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/staggered_entrance.dart';
import 'subscription_form_page.dart';
import 'widgets/subscription_card.dart';
import 'widgets/summary_card.dart';
import 'widgets/template_picker_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../currency/data/currency_providers.dart';

const _groupPadding = EdgeInsets.fromLTRB(20, 16, 20, 6);

class HomePage extends ConsumerStatefulWidget { // BURADA ARAMA GEÇMİŞİNİ SAKLIYORUZ !!!
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _category;
  bool _entrancePlayed = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subscriptions = ref.watch(subscriptionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WhenApp'),
        actions: [
          IconButton(
            key: const Key('import-statement-button'),
            tooltip: context.l10n.importTitle,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => context.push('/statement-import'),
          ),
        ],
      ),
      body: subscriptions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(context.l10n.genericError('$error'))),
        data: (list) {
          if (list.isEmpty) return const _EmptyState();

          final today = ref.watch(todayProvider);

          final active = list.where((s) => s.isActive).toList();
          final paused = list.where((s) => !s.isActive).toList();

          final categories = categoriesOf(list)
            ..sort(
              (a, b) => context.l10n
                  .category(a)
                  .compareTo(context.l10n.category(b)),
            );
          final selectedCategory =
          categories.contains(_category) ? _category : null;

          final filteredActive = filterSubscriptions(
            active,
            query: _query,
            category: selectedCategory,
          );
          final filteredPaused = filterSubscriptions(
            paused,
            query: _query,
            category: selectedCategory,
          );

          final items = filteredActive
              .map(
                (s) => (sub: s, next: nextPaymentDate(
                    s.startDate,
                    s.period,
                    from: today,
                    trialEnd: s.trialEndDate,
                  ),
                ),
          )
              .toList()
            ..sort((a, b) => a.next.compareTo(b.next));

          final summary = buildHomeSummary(
            ref.watch(totalsViewProvider).converted ?? list,
            today,
          );

          // Sıralı belirme yalnızca ilk veri gelişinde oynar; arama/filtre
          // sırasında yeniden oynamaz.
          final playEntrance = !_entrancePlayed;
          _entrancePlayed = true;

          // Üst kısım listeyle birlikte kayar; ödemelere daha çok yer kalır.
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              if (summary.monthlyTotals.isNotEmpty)
                SummaryCard(summary: summary),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchSubscriptions,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: context.l10n.clear,
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
                  ),
                ),
              ),
              if (categories.length > 1)
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(context.l10n.all),
                          selected: selectedCategory == null,
                          onSelected: (_) => setState(() => _category = null),
                        ),
                      ),
                      for (final c in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(context.l10n.category(c)),
                            selected: selectedCategory == c,
                            onSelected: (_) => setState(() => _category = c),
                          ),
                        ),
                    ],
                  ),
                ),
              if (items.isEmpty && filteredPaused.isEmpty) const _NoResults(),
              for (var i = 0; i < items.length; i++) ...[
                if (i == 0 ||
                    paymentGroupFor(today, items[i].next) !=
                        paymentGroupFor(today, items[i - 1].next))
                  SectionTitle(
                    context.l10n.group(paymentGroupFor(today, items[i].next)),
                    padding: _groupPadding,
                  ),
                StaggeredEntrance(
                  key: ValueKey('entrance-${items[i].sub.id}'),
                  index: i,
                  play: playEntrance,
                  child: SubscriptionCard(
                    subscription: items[i].sub,
                    nextDate: items[i].next,
                    daysLeft: daysBetween(today, items[i].next),
                  ),
                ),
              ],
              if (filteredPaused.isNotEmpty) ...[
                SectionTitle(
                  context.l10n.pausedCount(filteredPaused.length),
                  padding: _groupPadding,
                ),
                for (var i = 0; i < filteredPaused.length; i++)
                  StaggeredEntrance(
                    key: ValueKey('entrance-${filteredPaused[i].id}'),
                    index: items.length + i,
                    play: playEntrance,
                    child: SubscriptionCard(subscription: filteredPaused[i]),
                  ),
              ],
            ],
          );
        },
      ),
      floatingActionButton: const _AddButton(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_repeat,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(context.l10n.noSubscriptions, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              context.l10n.noSubscriptionsHint,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              key: const Key('empty-template-button'),
              onPressed: () async {
                final template = await showTemplatePickerSheet(context);
                if (template != null && context.mounted) {
                  context.push('/form', extra: template);
                }
              },
              icon: const Icon(Icons.bolt_outlined),
              label: Text(context.l10n.quickAddTemplate),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.push('/statement-import'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(context.l10n.bulkAddStatement),
            ),
          ],
        ),
      ),
    );
  }
}
class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Text(
        context.l10n.noResults,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
// Arama hiçbir aboneliğe uymazsa ekran boş kalmasın, kullanıcı ne olduğunu anlasın diye küçük bir mesaj gösteriyoruz.

/// "+" düğmesi; dokununca genişleyerek yeni abonelik formuna dönüşür.
class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.disableAnimationsOf(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
    );
    return OpenContainer(
      // Form alt menünün dışında, tam ekran açılır.
      useRootNavigator: true,
      transitionDuration:
          instant ? Duration.zero : const Duration(milliseconds: 400),
      closedShape: shape,
      closedElevation: 3,
      closedColor: scheme.primary,
      openColor: theme.scaffoldBackgroundColor,
      openBuilder: (context, _) => const SubscriptionFormPage(),
      closedBuilder: (context, open) => InkWell(
        key: const Key('add-fab'),
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, color: scheme.onPrimary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.l10n.addSubscription,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
