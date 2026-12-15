import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/core/database/app_database.dart';
import 'package:when_app/features/subscriptions/data/subscription_repository.dart';
import 'package:when_app/features/subscriptions/domain/billing_period.dart';

void main() {
  test('v2 veritabanı v3e yükselir, eski satır korunur', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // v2 şeması: üretilen kodla (app_database.g.dart) birebir aynı sütunlar.
          raw.execute('''
CREATE TABLE subscriptions (
  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL CHECK(LENGTH(name) BETWEEN 1 AND 100),
  amount REAL NOT NULL,
  currency TEXT NOT NULL DEFAULT 'TRY',
  period TEXT NOT NULL,
  start_date INTEGER NOT NULL,
  category TEXT NOT NULL DEFAULT 'Diğer',
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  trial_end_date INTEGER NULL
)''');
          raw.execute(
            "INSERT INTO subscriptions (name, amount, currency, period, start_date, category, is_active, trial_end_date) "
            "VALUES ('Netflix', 229.99, 'USD', 'monthly', 1767139200, 'Eğlence', 0, 1769817600)",
          );
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    final list = await SubscriptionRepository(db).watchAll().first;

    expect(list, hasLength(1));
    final s = list.single;
    expect(s.name, 'Netflix');
    expect(s.amount, 229.99);
    expect(s.currency, 'USD');
    expect(s.period, BillingPeriod.monthly);
    expect(s.startDate.millisecondsSinceEpoch, 1767139200 * 1000);
    expect(s.category, 'Eğlence');
    expect(s.isActive, isFalse);
    expect(s.trialEndDate!.millisecondsSinceEpoch, 1769817600 * 1000);
    expect(s.iconPath, isNull);
    expect(s.iconSource, isNull);
    expect(s.website, isNull);
    await db.close();
  });
}
