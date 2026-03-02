import 'package:drift/drift.dart';
import 'purchases_table.dart';

/// PurchaseItems table — each row belongs to one Purchase via [purchaseId].
class PurchaseItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Foreign key → Purchases.id
  IntColumn get purchaseId =>
      integer().references(Purchases, #id, onDelete: KeyAction.cascade)();

  TextColumn get articleName => text()();
  RealColumn get quantity => real()();
  RealColumn get purchasePrice => real()();
  RealColumn get totalPrice => real()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
