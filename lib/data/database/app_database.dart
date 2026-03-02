import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/purchases_table.dart';
import 'tables/purchase_items_table.dart';
import 'tables/logs_table.dart';
import 'daos/purchases_dao.dart';
import 'daos/purchase_items_dao.dart';
import 'daos/logs_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Purchases, PurchaseItems, Logs],
  daos: [PurchasesDao, PurchaseItemsDao, LogsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // ── Schema versioning ─────────────────────────────────────────────────────
  //
  // v1 → v2: Added `title` column to Purchases.
  //   SQLite does not support NOT NULL without a DEFAULT in ALTER TABLE,
  //   so we provide a default of '' for any existing rows.
  //   New inserts always supply a real title (validated in the provider).

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          // Fresh install: create all tables at current schema.
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // v1 → v2: add title column to purchases.
          if (from < 2) {
            await m.addColumn(
              purchases,
              purchases.title,
            );
            // Back-fill existing rows with a placeholder so NOT NULL is satisfied.
            await customStatement(
              "UPDATE purchases SET title = 'Untitled Purchase' WHERE title IS NULL OR title = ''",
            );
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'autokabely.db'));
    return NativeDatabase.createInBackground(file);
  });
}
