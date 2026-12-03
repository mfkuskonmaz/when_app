import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/app.dart';
import 'package:when_app/core/notifications/notification_service.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/features/notifications/data/notification_providers.dart';
import 'package:when_app/features/settings/data/settings_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> rescheduleAll(
    List<Subscription> subscriptions, {
    DateTime? now,
    int daysBefore = 1,
  }) async {}
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('takvim butonu takvim ekranı açılır ve oklar ayı değiştirir', (tester) async {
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

    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bu gün ödeme yok'), findsOneWidget);

    final now = DateTime.now();
    final thisMonth = formatMonth(now);
    final nextMonth = formatMonth(DateTime(now.year, now.month + 1));

    // Ay adı hem takvim başlığında hem de toplam satırında görünür.
    await tester.tap(find.byTooltip('Sonraki ay'));
    await tester.pumpAndSettle();
    expect(find.text(nextMonth), findsNWidgets(2));

    await tester.tap(find.byTooltip('Önceki ay'));
    await tester.pumpAndSettle();
    expect(find.text(thisMonth), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
