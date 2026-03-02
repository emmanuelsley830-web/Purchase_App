import 'package:drift/drift.dart';

/// Purchases table — v2 adds [title] column.
///
/// Schema history:
///   v1 — id, date, overallTotal, createdAt, updatedAt
///   v2 — + title (TextColumn, required, NOT NULL)
class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Human-readable purchase title, e.g. "Laptop Purchase".
  /// Required — cannot be empty or null.
  TextColumn get title => text()();

  DateTimeColumn get date => dateTime()();
  RealColumn get overallTotal => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
