import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/app.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> rescheduleAll(
    List<Subscription> subscriptions, {
    DateTime? now,
  }) async {}
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('takvim butonu takvim ekranını hatasız açar', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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

    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bu gün ödeme yok'), findsOneWidget);
  });
}
