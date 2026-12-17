import 'package:drift/drift.dart';

/// Bir aboneliğin tutarı değiştiğinde eski ve yeni fiyatı tarihiyle saklar.
@DataClassName('PriceChangeRow')
class PriceChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subscriptionId => integer()();
  RealColumn get oldAmount => real()();
  RealColumn get newAmount => real()();
  TextColumn get currency => text()();
  DateTimeColumn get changedAt => dateTime()();
}
