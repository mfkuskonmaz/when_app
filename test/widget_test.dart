import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/app/app.dart';
import 'package:when_app/features/subscriptions/data/providers.dart';
import 'package:when_app/features/subscriptions/domain/subscription.dart';

void main() {
  testWidgets('abonelik yoksa boş durum gösterilir', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          subscriptionsProvider.overrideWith(
                (ref) => Stream.value(<Subscription>[]),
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