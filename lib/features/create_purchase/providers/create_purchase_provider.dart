import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

// ── Row model ──────────────────────────────────────────────────────────────

class PurchaseRow {
  final String localId; // UI key only — not a DB id
  final int? dbItemId;  // set when editing an existing item
  final String articleName;
  final double quantity;
  final double purchasePrice;

  const PurchaseRow({
    required this.localId,
    this.dbItemId,
    this.articleName = '',
    this.quantity = 0,
    this.purchasePrice = 0,
  });

  double get total => quantity * purchasePrice;

  PurchaseRow copyWith({
    String? articleName,
    double? quantity,
    double? purchasePrice,
  }) =>
      PurchaseRow(
        localId: localId,
        dbItemId: dbItemId,
        articleName: articleName ?? this.articleName,
        quantity: quantity ?? this.quantity,
        purchasePrice: purchasePrice ?? this.purchasePrice,
      );
}

// ── State ──────────────────────────────────────────────────────────────────

enum PurchaseFormMode { create, edit }

class CreatePurchaseState {
  final PurchaseFormMode mode;
  final int? editingPurchaseId; // non-null when mode == edit
  final String title;
  final List<PurchaseRow> rows;
  final bool isSaving;
  final String? error;
  final bool saved;

  const CreatePurchaseState({
    this.mode = PurchaseFormMode.create,
    this.editingPurchaseId,
    this.title = '',
    this.rows = const [],
    this.isSaving = false,
    this.error,
    this.saved = false,
  });

  double get overallTotal =>
      rows.fold(0.0, (sum, r) => sum + r.total);

  bool get isEditMode => mode == PurchaseFormMode.edit;

  CreatePurchaseState copyWith({
    PurchaseFormMode? mode,
    int? editingPurchaseId,
    String? title,
    List<PurchaseRow>? rows,
    bool? isSaving,
    String? error,
    bool? saved,
  }) =>
      CreatePurchaseState(
        mode: mode ?? this.mode,
        editingPurchaseId: editingPurchaseId ?? this.editingPurchaseId,
        title: title ?? this.title,
        rows: rows ?? this.rows,
        isSaving: isSaving ?? this.isSaving,
        error: error,
        saved: saved ?? this.saved,
      );
}

// ── Notifier ───────────────────────────────────────────────────────────────

class CreatePurchaseNotifier extends StateNotifier<CreatePurchaseState> {
  final AppDatabase _db;

  CreatePurchaseNotifier(this._db) : super(const CreatePurchaseState()) {
    addRow();
  }

  // ── Edit mode initialisation ─────────────────────────────────────────────

  /// Call this immediately after pushing the screen in edit mode.
  /// Pre-fills title and all rows from the existing purchase.
  void loadForEdit({
    required Purchase purchase,
    required List<PurchaseItem> items,
  }) {
    final rows = items
        .map((item) => PurchaseRow(
              localId: 'edit_${item.id}',
              dbItemId: item.id,
              articleName: item.articleName,
              quantity: item.quantity,
              purchasePrice: item.purchasePrice,
            ))
        .toList();

    state = CreatePurchaseState(
      mode: PurchaseFormMode.edit,
      editingPurchaseId: purchase.id,
      title: purchase.title,
      rows: rows.isNotEmpty ? rows : [],
    );

    if (rows.isEmpty) addRow();
  }

  // ── Row management ────────────────────────────────────────────────────────

  void addRow() {
    final row = PurchaseRow(
      localId: DateTime.now().microsecondsSinceEpoch.toString(),
    );
    state = state.copyWith(rows: [...state.rows, row]);
  }

  void setTitle(String value) => state = state.copyWith(title: value);

  void updateRow(
    String localId, {
    String? articleName,
    double? quantity,
    double? purchasePrice,
  }) {
    state = state.copyWith(
      rows: state.rows.map((r) {
        if (r.localId != localId) return r;
        return r.copyWith(
          articleName: articleName,
          quantity: quantity,
          purchasePrice: purchasePrice,
        );
      }).toList(),
    );
  }

  void deleteRow(String localId) {
    state = state.copyWith(
      rows: state.rows.where((r) => r.localId != localId).toList(),
    );
  }

  // ── Validation ────────────────────────────────────────────────────────────

  String? _validate() {
    if (state.title.trim().isEmpty) return 'Purchase title cannot be empty.';
    if (state.rows.isEmpty) return 'Add at least one item.';
    for (final r in state.rows) {
      if (r.articleName.trim().isEmpty) {
        return 'All rows must have an article name.';
      }
      if (r.quantity <= 0) return 'Quantity must be greater than 0.';
      if (r.purchasePrice <= 0) return 'Price must be greater than 0.';
    }
    return null;
  }

  // ── Save (CREATE) ─────────────────────────────────────────────────────────

  Future<void> savePurchase() async {
    final err = _validate();
    if (err != null) {
      state = state.copyWith(error: err);
      return;
    }
    state = state.copyWith(isSaving: true, error: null);

    try {
      if (state.isEditMode) {
        await _performUpdate();
      } else {
        await _performCreate();
      }

      // Reset to blank create form on success.
      state = const CreatePurchaseState(saved: true);
      addRow();
    } catch (e, st) {
      // ignore: avoid_print
      print('savePurchase error: $e\n$st');
      state = state.copyWith(isSaving: false, error: 'Save failed: $e');
    }
  }

  Future<void> _performCreate() async {
    final now = DateTime.now();
    final purchaseId = await _db.purchasesDao.insertPurchase(
      title: state.title.trim(),
      date: now,
      overallTotal: state.overallTotal,
    );
    for (final row in state.rows) {
      await _db.purchaseItemsDao.insertItem(
        purchaseId: purchaseId,
        articleName: row.articleName.trim(),
        quantity: row.quantity,
        purchasePrice: row.purchasePrice,
        totalPrice: row.total,
      );
    }
    await _db.logsDao.insertLog(
      action: 'Purchase created: ${state.title.trim()}',
      entityType: 'purchase',
      entityId: purchaseId,
    );
  }

  Future<void> _performUpdate() async {
    final purchaseId = state.editingPurchaseId!;
    final title = state.title.trim();

    // 1. Update purchase header (title + recalculated total + updatedAt).
    await _db.purchasesDao.updatePurchaseHeader(
      id: purchaseId,
      title: title,
      overallTotal: state.overallTotal,
    );

    // 2. Delete ALL existing items for this purchase, then re-insert.
    //    This is the safest strategy: no orphans, no duplicates.
    await _db.purchaseItemsDao.deleteItemsForPurchase(purchaseId);
    for (final row in state.rows) {
      await _db.purchaseItemsDao.insertItem(
        purchaseId: purchaseId,
        articleName: row.articleName.trim(),
        quantity: row.quantity,
        purchasePrice: row.purchasePrice,
        totalPrice: row.total,
      );
    }

    // 3. Log.
    await _db.logsDao.insertLog(
      action: 'Purchase updated: $title',
      entityType: 'purchase',
      entityId: purchaseId,
    );
  }

  void clearSaved() => state = state.copyWith(saved: false);
}

// ── Provider ───────────────────────────────────────────────────────────────

final createPurchaseProvider = StateNotifierProvider.autoDispose<
    CreatePurchaseNotifier, CreatePurchaseState>(
  (ref) => CreatePurchaseNotifier(ref.watch(databaseProvider)),
);
