import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/days_chip.dart';
import '../../data/providers.dart';
import '../../domain/subscription.dart';
import '../../domain/trial.dart';

/// Ana sayfadaki abonelik kartı. Sola kaydırınca silme onayı açılır.
/// [nextDate] verilmezse abonelik duraklatılmış sayılır.
class SubscriptionCard extends ConsumerWidget {
  const SubscriptionCard({
    super.key,
    required this.subscription,
    this.nextDate,
    this.daysLeft,
    this.leading,
  });

  final Subscription subscription;
  final DateTime? nextDate;
  final int? daysLeft;
  final Widget? leading;

  bool get _paused => nextDate == null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = subscription;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final trial = trialDaysLeft(s, DateTime.now());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Dismissible(
        key: ValueKey(s.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(18),
          ),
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
          child: Material(
            color: colors.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.push('/form', extra: s),
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: colors.cardShadow,
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    leading ?? _InitialLeading(name: s.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            _paused
                                ? 'Duraklatıldı · ${s.period.label}'
                                : '${formatDate(nextDate!)} · ${s.period.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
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
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatMoney(s.amount, s.currency),
                          style: theme.textTheme.titleMedium,
                        ),
                        if (daysLeft != null) ...[
                          const SizedBox(height: 4),
                          DaysChip(daysLeft: daysLeft!),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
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

/// Görsel verilmediğinde kullanılan baş harfli yuvarlak kare.
class _InitialLeading extends StatelessWidget {
  const _InitialLeading({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.urgencyBg(Urgency.far),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        name.characters.first.toUpperCase(),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.urgencyFg(Urgency.far),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
