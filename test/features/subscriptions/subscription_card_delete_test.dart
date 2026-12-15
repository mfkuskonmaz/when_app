import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/theme.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/logos/data/icon_storage.dart';
import 'package:when_app/features/logos/data/logo_providers.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';
import 'package:when_app/features/subscriptions/domain/icon_source.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';
import 'package:when_app/features/subscriptions/presentation/widgets/subscription_card.dart';

void main() {
  testWidgets('kaydırarak silmede görsel dosyası da silinir', (tester) async {
    final dir = Directory.systemTemp.createTempSync('card_delete');
    addTearDown(() => dir.deleteSync(recursive: true));
    final icon = File('${dir.path}/icon.jpg')..writeAsBytesSync([1]);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = SubscriptionRepository(db);
    await tester.runAsync(
      () => repo.add(
        Subscription(
          // Marka logosu gösterilir; dosya açılmaz, Windows'ta silme kilitlenmez.
          name: 'Netflix',
          amount: 10,
          period: BillingPeriod.monthly,
          startDate: DateTime(2026, 1, 1),
          iconPath: icon.path,
          iconSource: IconSource.downloaded,
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          iconStorageProvider.overrideWithValue(IconStorage(() async => dir)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                final subs = ref.watch(subscriptionsProvider).value ?? [];
                return ListView(
                  children: [
                    for (final s in subs) SubscriptionCard(subscription: s),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SubscriptionCard), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    // Dosya silme gerçek G/Ç olduğu için gerçek zamanda beklenir.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SubscriptionCard), findsNothing);
    expect(icon.existsSync(), isFalse);

    // Drift akışlarının zamanlayıcıları kapanmadan önce bitsin.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
