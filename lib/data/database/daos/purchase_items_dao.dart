import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/purchase_items_table.dart';

part 'purchase_items_dao.g.dart';

/// DAO for the [PurchaseItems] table.
@DriftAccessor(tables: [PurchaseItems])
class PurchaseItemsDao extends DatabaseAccessor<AppDatabase>
    with _$PurchaseItemsDaoMixin {
  PurchaseItemsDao(AppDatabase db) : super(db);

  // ── READ ──────────────────────────────────────────────────────────────────

  /// Returns all items belonging to [purchaseId].
  Future<List<PurchaseItem>> getItemsForPurchase(int purchaseId) =>
      (select(purchaseItems)
            ..where((t) => t.purchaseId.equals(purchaseId)))
          .get();

  /// Watches items for [purchaseId] in real time.
  Stream<List<PurchaseItem>> watchItemsForPurchase(int purchaseId) =>
      (select(purchaseItems)
            ..where((t) => t.purchaseId.equals(purchaseId)))
          .watch();

  // ── CREATE ────────────────────────────────────────────────────────────────

  /// Inserts a single purchase item. Returns the new row's id.
  ///
  /// Every field uses [Value()] because [PurchasesCompanion.insert] requires
  /// it for non-required (i.e. non-primary-key) columns.
  Future<int> insertItem({
    required int purchaseId,
    required String articleName,
    required double quantity,
    required double purchasePrice,
    required double totalPrice,
  }) =>
      into(purchaseItems).insert(
        PurchaseItemsCompanion.insert(
          purchaseId: purchaseId,
          articleName: articleName,
          quantity: quantity,
          purchasePrice: purchasePrice,
          totalPrice: totalPrice,
        ),
      );

  // ── UPDATE ────────────────────────────────────────────────────────────────

  /// Replaces the item row with updated data.
  Future<bool> updateItem(PurchaseItem item) =>
      update(purchaseItems).replace(item);

  /// Partially updates an item (only the provided fields change).
  Future<void> patchItem({
    required int id,
    String? articleName,
    double? quantity,
    double? purchasePrice,
    double? totalPrice,
  }) =>
      (update(purchaseItems)..where((t) => t.id.equals(id))).write(
        PurchaseItemsCompanion(
          articleName:
              articleName != null ? Value(articleName) : const Value.absent(),
          quantity: quantity != null ? Value(quantity) : const Value.absent(),
          purchasePrice: purchasePrice != null
              ? Value(purchasePrice)
              : const Value.absent(),
          totalPrice:
              totalPrice != null ? Value(totalPrice) : const Value.absent(),
        ),
      );

  // ── DELETE ────────────────────────────────────────────────────────────────

  /// Deletes a single item by [id].
  Future<int> deleteItem(int id) =>
      (delete(purchaseItems)..where((t) => t.id.equals(id))).go();

  /// Deletes ALL items belonging to [purchaseId].
  Future<int> deleteItemsForPurchase(int purchaseId) =>
      (delete(purchaseItems)
            ..where((t) => t.purchaseId.equals(purchaseId)))
          .go();
}
