import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../data/providers.dart';
import '../domain/payment_schedule.dart';
import '../domain/subscription.dart'; // summarize kısmını buradan alıyor
import '../../stats/domain/spending_stats.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../../notifications/data/notification_providers.dart';
import '../domain/subscription_filter.dart';
import '../domain/trial.dart';

class HomePage extends ConsumerStatefulWidget { // BURADA ARAMA GEÇMİŞİNİ SAKLIYORUZ !!!
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _category;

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
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.notifications_active_outlined),
              tooltip: 'Test bildirimi (sadece debug)',
              onPressed: () async {
                final service = ref.read(notificationServiceProvider);
                await service.requestPermission();
                await service.sendTest();
              },
            ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Takvim',
            onPressed: () => context.push('/calendar'),
          ),
          IconButton(
            icon: const Icon(Icons.pie_chart_outline),
            tooltip: 'Özet',
            onPressed: () => context.push('/stats'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ayarlar',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: subscriptions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Bir hata oluştu: $error')),
        data: (list) {
          if (list.isEmpty) return const _EmptyState();

          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);

          final active = list.where((s) => s.isActive).toList();
          final paused = list.where((s) => !s.isActive).toList();

          final categories = categoriesOf(list);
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
                    trialEnd: s.trialEndDate,
                  ),
                ),
          )
              .toList()
            ..sort((a, b) => a.next.compareTo(b.next));

          final currencies = active.map((s) => s.currency).toSet().toList()
            ..sort();

          return Column(
            children: [
              if (currencies.isNotEmpty)
                _MonthlyTotalCard(
                  totals: {
                    for (final c in currencies)
                      c: summarize(list, c, now: now).monthlyTotal,
                  },
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Abonelik ara',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Temizle',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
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
                          label: const Text('Tümü'),
                          selected: selectedCategory == null,
                          onSelected: (_) => setState(() => _category = null),
                        ),
                      ),
                      for (final c in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: selectedCategory == c,
                            onSelected: (_) => setState(() => _category = c),
                          ),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: items.isEmpty && filteredPaused.isEmpty
                    ? const _NoResults()
                    : ListView(
                  padding: const EdgeInsets.only(bottom: 88),
                  children: [
                    for (final item in items) ...[
                      _SubscriptionTile(
                        subscription: item.sub,
                        nextDate: item.next,
                        daysLeft: item.next.difference(today).inDays,
                      ),
                      const Divider(height: 1),
                    ],
                    if (filteredPaused.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                        child: Text(
                          'Duraklatılanlar (${filteredPaused.length})',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      for (final s in filteredPaused) ...[
                        _SubscriptionTile(subscription: s),
                        const Divider(height: 1),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/form'),
        icon: const Icon(Icons.add),
        label: const Text('Abonelik ekle'),
      ),
    );
  }
}

/// Aylık toplam kartı. Farklı para birimleri toplanmaz, her biri ayrı satırda.
class _MonthlyTotalCard extends StatelessWidget {
  const _MonthlyTotalCard({required this.totals});

  final Map<String, double> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onPrimaryContainer;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aylık toplam',
              style: theme.textTheme.labelLarge?.copyWith(color: textColor),
            ),
            const SizedBox(height: 4),
            for (final e in totals.entries)
              Text(
                formatMoney(e.value, e.key),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionTile extends ConsumerWidget {
  const _SubscriptionTile({
    required this.subscription,
    this.nextDate,
    this.daysLeft,
  });

  final Subscription subscription;
  final DateTime? nextDate;
  final int? daysLeft;

  /// Duraklatılmış abonelikte sonraki ödeme tarihi verilmez.
  bool get _paused => nextDate == null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = subscription;
    final theme = Theme.of(context);
    final trial = trialDaysLeft(s, DateTime.now());

    return Dismissible(
      key: ValueKey(s.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: theme.colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      confirmDismiss: (direction) => _confirmDelete(context, s.name),
      onDismissed: (direction) {
        ref.read(subscriptionRepositoryProvider).delete(s.id!);
      },
      child: Opacity(
        opacity: _paused ? 0.55 : 1,
        child: ListTile(
          leading: CircleAvatar(
            child: Text(s.name.characters.first.toUpperCase()),
          ),
          title: Text(s.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _paused
                    ? 'Duraklatıldı · ${s.period.label}'
                    : '${formatDate(nextDate!)} · ${s.period.label}',
              ),
              if (trial != null && !_paused)
                Text(
                  trialLabel(trial),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(s.amount, s.currency),
                style: theme.textTheme.titleMedium,
              ),
              if (daysLeft != null)
                Text(
                  daysLeftLabel(daysLeft!),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          onTap: () => context.push('/form', extra: s),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abonelik silinsin mi?'),
        content: Text('"$name" aboneliği kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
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
            Text('Henüz abonelik yok', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Sağ alttaki butonla ilk aboneliğini ekle.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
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
    return Center(
      child: Text(
        'Sonuç bulunamadı',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
// Arama hiçbir aboneliğe uymazsa ekran boş kalmasın, kullanıcı ne olduğunu anlasın diye küçük bir mesaj gösteriyoruz.