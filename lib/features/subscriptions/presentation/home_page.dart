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

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          IconButton( //Ekranı yazmak yetmiyor, kullanıcının oraya ulaşacağı bir yol olması gerek. tooltip ikona uzun basınca isim gösteriyor ve ekran okuyucular için erişilebilirlik sağlıyor.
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
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);

          final items =
              list
                  .where((s) => s.isActive)
                  .map(
                    (s) =>
                        (sub: s, next: nextPaymentDate(s.startDate, s.period)),
                  )
                  .toList()
                ..sort((a, b) => a.next.compareTo(b.next));

          if (items.isEmpty) return const _EmptyState();

          final currencies = items.map((e) => e.sub.currency).toSet().toList()
            ..sort();

          return Column(
            children: [
              _MonthlyTotalCard(
                totals: {
                  for (final c in currencies)
                    c: summarize(list, c).monthlyTotal,
                },
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _SubscriptionTile(
                      subscription: item.sub,
                      nextDate: item.next,
                      daysLeft: item.next.difference(today).inDays,
                    );
                  },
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
    required this.nextDate,
    required this.daysLeft,
  });

  final Subscription subscription;
  final DateTime nextDate;
  final int daysLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = subscription;
    final theme = Theme.of(context);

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
      child: ListTile(
        leading: CircleAvatar(
          child: Text(s.name.characters.first.toUpperCase()),
        ),
        title: Text(s.name),
        subtitle: Text('${formatDate(nextDate)} · ${s.period.label}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatMoney(s.amount, s.currency),
              style: theme.textTheme.titleMedium,
            ),
            Text(daysLeftLabel(daysLeft), style: theme.textTheme.bodySmall),
          ],
        ),
        onTap: () => context.push('/form', extra: s),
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
