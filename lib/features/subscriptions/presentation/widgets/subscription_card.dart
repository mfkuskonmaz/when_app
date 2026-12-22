import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/time/today_provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/days_chip.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../logos/data/logo_providers.dart';
import '../../../logos/presentation/subscription_avatar.dart';
import '../../data/providers.dart';
import '../../domain/price_change.dart';
import '../../domain/subscription.dart';
import '../../domain/trial.dart';
import '../../../../l10n/l10n.dart';

/// Ana sayfadaki abonelik kartı. Sola kaydırınca silme onayı açılır.
/// [nextDate] verilmezse abonelik duraklatılmış sayılır.
class SubscriptionCard extends ConsumerStatefulWidget {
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

  @override
  ConsumerState<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends ConsumerState<SubscriptionCard> {
  /// Kaydırma ilerlemesi (0-1); çöp ikonu buna göre büyür.
  double _dragProgress = 0;

  Subscription get subscription => widget.subscription;
  DateTime? get nextDate => widget.nextDate;
  int? get daysLeft => widget.daysLeft;
  Widget? get leading => widget.leading;
  bool get _paused => nextDate == null;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final trial = trialDaysLeft(s, ref.watch(todayProvider));
    final today = ref.watch(todayProvider);
    final changes = sortedChanges(
      (ref.watch(priceChangesProvider).asData?.value ?? const <PriceChange>[])
          .where((c) => c.subscriptionId == s.id)
          .toList(),
      since: today.subtract(const Duration(days: 365)),
    );
    final lastChange = changes.isEmpty ? null : changes.last;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Dismissible(
        key: ValueKey(s.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: colors.urgencyBg(Urgency.near),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: Transform.scale(
            key: const Key('delete-icon-scale'),
            scale: (0.6 + 0.65 * _dragProgress).clamp(0.6, 1.25),
            child: Icon(
              Icons.delete_outline,
              color: colors.urgencyFg(Urgency.near),
            ),
          ),
        ),
        onUpdate: (details) {
          if (details.progress != _dragProgress) {
            setState(() => _dragProgress = details.progress);
          }
        },
        confirmDismiss: (direction) => _confirmDelete(context, s.name),
        onDismissed: (direction) async {
          final storage = ref.read(iconStorageProvider);
          await ref.read(subscriptionRepositoryProvider).delete(s.id!);
          await storage.delete(s.iconPath).catchError((_) {});
        },
        child: PressableScale(
          child: Opacity(
            opacity: _paused ? 0.55 : 1,
            // Gölge dıştaki DecoratedBox'ta olmalı; Material içindeki Ink
            // gölgeyi kartın içine çizerdi.
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                boxShadow: colors.cardShadow,
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/form', extra: s),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        leading ??
                            SubscriptionAvatar(
                              subscription: s,
                              heroTag: 'avatar-${s.id}',
                            ),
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
                                    ? '${context.l10n.paused} · ${context.l10n.period(s.period)}'
                                    : '${formatDate(nextDate!)} · ${context.l10n.period(s.period)}',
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
                              if (lastChange != null && !s.isVariableAmount)
                                Text(
                                  '${lastChange.isIncrease ? context.l10n.priceIncreased : context.l10n.priceDecreased}: '
                                  '${formatMoney(lastChange.oldAmount, lastChange.currency)}'
                                  ' → '
                                  '${formatMoney(lastChange.newAmount, lastChange.currency)} '
                                  '(${percentChangeLabel(lastChange.percent)})',
                                  key: const Key('price-change-note'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: lastChange.isIncrease
                                        ? theme.colorScheme.error
                                        : colors.positive,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Uzun tutar ya da büyük yazı kartı taşırmaz, küçülür.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  amountLabel(s),
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (daysLeft != null) ...[
                                  const SizedBox(height: 4),
                                  DaysChip(daysLeft: daysLeft!),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
        title: Text(context.l10n.deleteTitle),
        content: Text(context.l10n.deleteBody(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
  }
}
