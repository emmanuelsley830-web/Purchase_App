import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final purchasesByDateProvider =
    FutureProvider.autoDispose.family<List<Purchase>, DateTime>((ref, date) {
  final db = ref.watch(databaseProvider);
  return db.purchasesDao.getPurchasesByDate(date);
});

final purchaseItemsProvider =
    FutureProvider.autoDispose.family<List<PurchaseItem>, int>((ref, purchaseId) {
  final db = ref.watch(databaseProvider);
  return db.purchaseItemsDao.getItemsForPurchase(purchaseId);
});
