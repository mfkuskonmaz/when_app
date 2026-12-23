import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:when_app/features/settings/data/language_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/time/today_provider.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/domain/subscription.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Abonelikler, hatırlatma günü ya da gün değişince hatırlatmaları yeniden
/// planlar. Gün değişimi planlama ufkunu ileri taşır.
final reminderSyncProvider = Provider<void>((ref) {
  final service = ref.watch(notificationServiceProvider);
  final daysBefore = ref.watch(reminderDaysProvider);
  final monthlySummary = ref.watch(monthlySummaryNotificationProvider);
  ref.watch(todayProvider);
  // Dil değişince planlı bildirimlerin metni de yenilenir.
  ref.watch(appLocaleProvider);

  // Kategori gibi bildirimi etkilemeyen değişikliklerde her şeyi yeniden
  // kurmamak için yalnızca ilgili alanlar karşılaştırılır.
  List<Object?>? lastKey;
  ref.listen(subscriptionsProvider, (previous, next) {
    next.whenData((list) {
      final key = _reminderKey(list);
      if (lastKey != null && listEquals(lastKey, key)) return;
      lastKey = key;
      service.rescheduleAll(
        list,
        daysBefore: daysBefore,
        monthlySummary: monthlySummary,
      );
    });
  }, fireImmediately: true);
});

/// Hatırlatmaların içeriğini, görselini ve zamanını belirleyen alanlar.
List<Object?> _reminderKey(List<Subscription> list) => [
      for (final s in list)
        if (s.isActive)
          (
            s.id,
            s.name,
            s.amount,
            s.currency,
            s.period,
            s.startDate,
            s.trialEndDate,
            s.isVariableAmount,
            s.iconPath,
            s.iconSource,
          ),
    ];