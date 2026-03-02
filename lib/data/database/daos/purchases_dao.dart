import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/purchases_table.dart';
import '../tables/purchase_items_table.dart';

part 'purchases_dao.g.dart';

@DriftAccessor(tables: [Purchases, PurchaseItems])
class PurchasesDao extends DatabaseAccessor<AppDatabase>
    with _$PurchasesDaoMixin {
  PurchasesDao(AppDatabase db) : super(db);

  // ── READ ──────────────────────────────────────────────────────────────────

  Future<List<Purchase>> getAllPurchases() =>
      (select(purchases)..orderBy([(t) => OrderingTerm.desc(t.date)])).get();

  Stream<List<Purchase>> watchAllPurchases() =>
      (select(purchases)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  Future<List<Purchase>> getPurchasesByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(purchases)
          ..where((t) => t.date.isBetweenValues(start, end))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  // ── CREATE ────────────────────────────────────────────────────────────────

  /// Inserts a new purchase. Returns the auto-generated id.
  Future<int> insertPurchase({
    required String title,
    required DateTime date,
    required double overallTotal,
  }) =>
      into(purchases).insert(
        PurchasesCompanion.insert(
          title: title,
          date: date,
          overallTotal: Value(overallTotal),
        ),
      );

  // ── UPDATE ────────────────────────────────────────────────────────────────

  /// Updates the header fields of an existing purchase (title, total, updatedAt).
  Future<void> updatePurchaseHeader({
    required int id,
    required String title,
    required double overallTotal,
  }) =>
      (update(purchases)..where((t) => t.id.equals(id))).write(
        PurchasesCompanion(
          title: Value(title),
          overallTotal: Value(overallTotal),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// Full data-class replacement (used internally when you have a full object).
  Future<bool> replacePurchase(Purchase purchase) =>
      update(purchases).replace(purchase);

  // ── DELETE ────────────────────────────────────────────────────────────────

  Future<int> deletePurchase(int id) =>
      (delete(purchases)..where((t) => t.id.equals(id))).go();
}
