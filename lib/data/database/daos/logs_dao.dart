import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/logs_table.dart';

part 'logs_dao.g.dart';

/// DAO for the [Logs] table.
@DriftAccessor(tables: [Logs])
class LogsDao extends DatabaseAccessor<AppDatabase> with _$LogsDaoMixin {
  LogsDao(AppDatabase db) : super(db);

  // ── READ ──────────────────────────────────────────────────────────────────

  /// Returns all logs ordered newest-first as a one-shot future.
  Future<List<Log>> getAllLogs() =>
      (select(logs)..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).get();

  /// Watches all logs in real time, newest first.
  Stream<List<Log>> watchAllLogs() =>
      (select(logs)..orderBy([(t) => OrderingTerm.desc(t.timestamp)])).watch();

  // ── CREATE ────────────────────────────────────────────────────────────────

  /// Inserts a new log entry and returns its auto-generated id.
  ///
  /// [entityType] and [entityId] are optional — use [Value.absent()] when
  /// not applicable so Drift writes NULL to the column.
  Future<int> insertLog({
    required String action,
    String? entityType,
    int? entityId,
  }) =>
      into(logs).insert(
        LogsCompanion.insert(
          action: action,
          // Nullable columns: use Value(x) when present, Value.absent() when not.
          entityType:
              entityType != null ? Value(entityType) : const Value.absent(),
          entityId: entityId != null ? Value(entityId) : const Value.absent(),
        ),
      );

  // ── DELETE ────────────────────────────────────────────────────────────────

  /// Clears ALL log rows. Returns the number of deleted rows.
  Future<int> clearAllLogs() => delete(logs).go();
}
