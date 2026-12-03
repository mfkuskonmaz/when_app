import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/app/app.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> rescheduleAll(
      List<Subscription> subscriptions, {
        DateTime? now,
        int daysBefore = 1,
      }) async {}
}

void main() {
  testWidgets('abonelik yoksa boş durum gösterilir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          subscriptionsProvider.overrideWith(
                (ref) => Stream.value(<Subscription>[]),
          ),
          notificationServiceProvider.overrideWithValue(
            _FakeNotificationService(),
          ),
        ],
        child: const WhenApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WhenApp'), findsOneWidget);
    expect(find.text('Henüz abonelik yok'), findsOneWidget);
  });
}