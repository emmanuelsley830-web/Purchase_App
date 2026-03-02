import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

final logsProvider = StreamProvider.autoDispose<List<Log>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.logsDao.watchAllLogs();
});
