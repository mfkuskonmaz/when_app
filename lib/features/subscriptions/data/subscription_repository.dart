import 'package:drift/drift.dart';      /* SubscriptionRow: Drift’in ürettiği, veritabanına ait sınıf
                                         Subscription: bizim domain modelimiz, UI ve iş mantığı bunu kullanır
                                         Repository ikisi arasında dönüşüm yapar, böylece veritabanını değiştirsen UI etkilenmez */

import '../../../core/database/app_database.dart';
import '../domain/icon_source.dart';
import '../domain/price_change.dart';
import '../domain/subscription.dart';

typedef RestoredSubscription = ({
  Subscription subscription,
  List<PriceChange> changes,
});

class SubscriptionRepository {
  SubscriptionRepository(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Stream<List<Subscription>> watchAll() {
    final query = _db.select(_db.subscriptions)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  Future<int> add(Subscription s) {
    return _db.into(_db.subscriptions).insert(_toCompanion(s));
  }

  /// Görsel sütunlarını yazmaz: form açıkken arka planda indirilen logo
  /// ezilmesin. Görsel değişiklikleri [setIcon] ile yapılır.
  /// Sabit tutarlı bir aboneliğin tutarı aynı para biriminde değişirse eski
  /// ve yeni fiyat tarihiyle birlikte fiyat geçmişine yazılır.
  Future<void> update(Subscription s) {
    return _db.transaction(() async {
      final old = await (_db.select(_db.subscriptions)
            ..where((t) => t.id.equals(s.id!)))
          .getSingleOrNull();

      await (_db.update(_db.subscriptions)..where((t) => t.id.equals(s.id!)))
          .write(
            _toCompanion(s).copyWith(
              iconPath: const Value.absent(),
              iconSource: const Value.absent(),
            ),
          );

      if (old != null &&
          !old.isVariableAmount &&
          !s.isVariableAmount &&
          old.currency == s.currency &&
          old.amount > 0 &&
          s.amount > 0 &&
          (s.amount - old.amount).abs() > 0.005) {
        await _db.into(_db.priceChanges).insert(
              PriceChangesCompanion.insert(
                subscriptionId: s.id!,
                oldAmount: old.amount,
                newAmount: s.amount,
                currency: s.currency,
                changedAt: _clock(),
              ),
            );
      }
    });
  }

  /// Tüm aboneliklerin fiyat değişikliklerini eskiden yeniye sıralı izler.
  Stream<List<PriceChange>> watchPriceChanges() {
    final query = _db.select(_db.priceChanges)
      ..orderBy([(t) => OrderingTerm.asc(t.changedAt)]);
    return query.watch().map(
          (rows) => rows
              .map(
                (r) => PriceChange(
                  id: r.id,
                  subscriptionId: r.subscriptionId,
                  oldAmount: r.oldAmount,
                  newAmount: r.newAmount,
                  currency: r.currency,
                  changedAt: r.changedAt,
                ),
              )
              .toList(),
        );
  }

  /// Yalnızca görsel sütunlarını yazar.
  Future<void> setIcon(
    int id, {
    required String? path,
    required IconSource? source,
  }) {
    return (_db.update(_db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(iconPath: Value(path), iconSource: Value(source)),
    );
  }

  /// Görseli yalnızca satırda henüz görsel yoksa yazar; yazdıysa true döner.
  /// Arka plan indirmesi bu sırada atanmış bir fotoğrafı ezmesin diye.
  Future<bool> setIconIfEmpty(
    int id, {
    required String path,
    required IconSource source,
  }) async {
    final changed = await (_db.update(_db.subscriptions)
          ..where((t) => t.id.equals(id) & t.iconPath.isNull()))
        .write(
      SubscriptionsCompanion(iconPath: Value(path), iconSource: Value(source)),
    );
    return changed > 0;
  }

  Future<void> delete(int id) {
    return _db.transaction(() async {
      await (_db.delete(_db.priceChanges)
            ..where((t) => t.subscriptionId.equals(id)))
          .go();
      await (_db.delete(_db.subscriptions)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Bütün kayıtları tek işlemde siler ve yerine [items] ekler. Kimlikler
  /// yeniden verilir; hata olursa eski kayıtlar korunur.
  Future<void> replaceAll(List<RestoredSubscription> items) {
    return _db.transaction(() async {
      await _db.delete(_db.priceChanges).go();
      await _db.delete(_db.subscriptions).go();
      for (final item in items) {
        final id = await add(item.subscription);
        for (final c in item.changes) {
          await _db.into(_db.priceChanges).insert(
                PriceChangesCompanion.insert(
                  subscriptionId: id,
                  oldAmount: c.oldAmount,
                  newAmount: c.newAmount,
                  currency: c.currency,
                  changedAt: c.changedAt,
                ),
              );
        }
      }
    });
  }

  Subscription _toDomain(SubscriptionRow r) {
    return Subscription(
      id: r.id,
      name: r.name,
      amount: r.amount,
      currency: r.currency,
      period: r.period,
      startDate: r.startDate,
      category: r.category,
      isActive: r.isActive,
      trialEndDate: r.trialEndDate,
      iconPath: r.iconPath,
      iconSource: r.iconSource,
      website: r.website,
      isVariableAmount: r.isVariableAmount,
    );
  }

  SubscriptionsCompanion _toCompanion(Subscription s) {
    return SubscriptionsCompanion(
      name: Value(s.name),
      amount: Value(s.amount),
      currency: Value(s.currency),
      period: Value(s.period),
      startDate: Value(s.startDate),
      category: Value(s.category),
      isActive: Value(s.isActive),
      trialEndDate: Value(s.trialEndDate),
      iconPath: Value(s.iconPath),
      iconSource: Value(s.iconSource),
      website: Value(s.website),
      isVariableAmount: Value(s.isVariableAmount),
    );
  }
}