import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/core/time/today_provider.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/notifications/domain/reminder_schedule.dart';
import 'package:when_app/features/settings/data/language_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

class _CountingService extends NotificationService {
  int calls = 0;
  bool? lastMonthlySummary;
  String? lastTitle;

  @override
  Future<void> rescheduleAll(
    List<Subscription> subscriptions, {
    DateTime? now,
    int daysBefore = 1,
    bool monthlySummary = true,
  }) async {
    calls++;
    lastMonthlySummary = monthlySummary;
    lastTitle = reminderTitle(1, 'Netflix');
  }
}

final _netflix = Subscription(
  id: 1,
  name: 'Netflix',
  amount: 100,
  period: BillingPeriod.monthly,
  startDate: DateTime(2026, 1, 15),
);

void main() {
  late _CountingService service;
  late ProviderContainer container;
  late void Function(List<Subscription>) emit;
  var now = DateTime(2026, 5, 10);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    service = _CountingService();
    final controller = StreamController<List<Subscription>>();
    addTearDown(controller.close);
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      notificationServiceProvider.overrideWithValue(service),
      clockProvider.overrideWithValue(() => now),
      subscriptionsProvider.overrideWith((ref) => controller.stream),
    ]);
    emit = controller.add;
    emit([_netflix]);
    container.listen(reminderSyncProvider, (_, _) {});
    await container.pump();
    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() {
    container.dispose();
    Intl.defaultLocale = null;
  });

  Future<void> settle() async {
    await container.pump();
    await Future<void>.delayed(Duration.zero);
  }

  test('ilk listede planlanır', () {
    expect(service.calls, 1);
  });

  test('bildirimi etkilemeyen alan değişince yeniden planlanmaz', () async {
    emit([_netflix.copyWith(category: 'Eğlence')]);
    await settle();
    expect(service.calls, 1);
  });

  test('görsel değişince bildirim logosu için yeniden planlanır', () async {
    emit([
      _netflix.copyWith(iconPath: '/x.png', iconSource: IconSource.gallery),
    ]);
    await settle();
    expect(service.calls, 2);
  });

  test('tutar değişince yeniden planlanır', () async {
    emit([_netflix.copyWith(amount: 120)]);
    await settle();
    expect(service.calls, 2);
  });

  test('gün değişince yeniden planlanır', () async {
    now = DateTime(2026, 5, 11);
    container.read(todayProvider.notifier).refresh();
    await settle();
    expect(service.calls, 2);
    now = DateTime(2026, 5, 10);
  });

  test('değişken tutar işareti değişince yeniden planlanır', () async {
    emit([_netflix.copyWith(isVariableAmount: true)]);
    await settle();
    expect(service.calls, 2);
  });

  test('dil değişince bildirimler yeni dilde yeniden planlanır', () async {
    await container.read(languageProvider.notifier).set('de');
    await settle();
    expect(service.calls, 2);
    expect(service.lastTitle, 'Zahlung morgen fällig: Netflix');
  });

  test('aylık özet ayarı değişince yeniden planlanır', () async {
    expect(service.lastMonthlySummary, isTrue);
    await container
        .read(monthlySummaryNotificationProvider.notifier)
        .set(false);
    await settle();
    expect(service.calls, 2);
    expect(service.lastMonthlySummary, isFalse);
  });
}
