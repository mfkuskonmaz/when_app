import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';

import '../../../core/notifications/notification_service.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/data/providers.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Abonelikler veya hatırlatma günü değişince hatırlatmaları yeniden planlar.
final reminderSyncProvider = Provider<void>((ref) {
  final service = ref.watch(notificationServiceProvider);
  final daysBefore = ref.watch(reminderDaysProvider);

  ref.listen(subscriptionsProvider, (previous, next) {
    next.whenData(
          (list) => service.rescheduleAll(list, daysBefore: daysBefore),
    );
  }, fireImmediately: true);
});