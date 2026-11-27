import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_service.dart';
import '../../subscriptions/data/providers.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Abonelikler değişince hatırlatmaları yeniden planlar.
final reminderSyncProvider = Provider<void>((ref) {
  final service = ref.watch(notificationServiceProvider);
  ref.listen(subscriptionsProvider, (previous, next) {
    next.whenData((list) => service.rescheduleAll(list));
  }, fireImmediately: true);
});