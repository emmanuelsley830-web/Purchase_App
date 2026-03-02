import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';
import '../../create_purchase/presentation/create_purchase_screen.dart';
import '../providers/view_purchases_provider.dart';

class ViewPurchasesScreen extends ConsumerWidget {
  const ViewPurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final purchasesAsync =
        ref.watch(purchasesByDateProvider(selectedDate));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────
          _ViewHeader(
            selectedDate: selectedDate,
            onDateChanged: (d) =>
                ref.read(selectedDateProvider.notifier).state = d,
          ),

          // ── Body ──────────────────────────────────────────────────────
          Expanded(
            child: purchasesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (e, _) => Center(
                child: Text('Error: $e',
                    style: const TextStyle(color: AppColors.error)),
              ),
              data: (purchases) {
                if (purchases.isEmpty) {
                  return _EmptyState(date: selectedDate);
                }
                return ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: purchases.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _PurchaseCard(
                      purchase: purchases[index],
                      index: index + 1,
                      selectedDate: selectedDate,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── View header ────────────────────────────────────────────────────────────

class _ViewHeader extends StatelessWidget {
  const _ViewHeader({
    required this.selectedDate,
    required this.onDateChanged,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'View Purchases',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  // Date picker button
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now()
                            .add(const Duration(days: 1)),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppColors.gold,
                              surface: AppColors.primary,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) onDateChanged(picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today_rounded,
                              color: Colors.white.withOpacity(0.8),
                              size: 14),
                          const SizedBox(width: 6),
                          Text(
                            AppFormatters.formatDate(selectedDate),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.07),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.receipt_long_outlined,
                size: 38, color: AppColors.accent.withOpacity(0.5)),
          ),
          const SizedBox(height: 16),
          const Text(
            'No purchases found',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppFormatters.formatDate(date),
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ── Purchase card ──────────────────────────────────────────────────────────

class _PurchaseCard extends ConsumerStatefulWidget {
  const _PurchaseCard({
    required this.purchase,
    required this.index,
    required this.selectedDate,
  });

  final Purchase purchase;
  final int index;
  final DateTime selectedDate;

  @override
  ConsumerState<_PurchaseCard> createState() => _PurchaseCardState();
}

class _PurchaseCardState extends ConsumerState<_PurchaseCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final itemsAsync =
        ref.watch(purchaseItemsProvider(widget.purchase.id));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Index badge
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${widget.index}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Title + date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.purchase.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 11,
                            color: AppColors.textSecondary
                                .withOpacity(0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppFormatters.formatDate(
                                widget.purchase.date),
                            style: TextStyle(
                              color: AppColors.textSecondary
                                  .withOpacity(0.8),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Total
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      AppFormatters.formatCurrency(
                          widget.purchase.overallTotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'TOTAL',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary
                            .withOpacity(0.5),
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Action row ───────────────────────────────────────────────
          Padding(
            padding:
                const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                // Expand/collapse toggle
                GestureDetector(
                  onTap: () =>
                      setState(() => _expanded = !_expanded),
                  child: Row(
                    children: [
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _expanded ? 'Hide items' : 'View items',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),

                // ── EDIT button ─────────────────────────────────────
                _ActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit',
                  color: AppColors.accent,
                  backgroundColor:
                      AppColors.accent.withOpacity(0.08),
                  onTap: () => _openEdit(context),
                ),
                const SizedBox(width: 8),

                // ── DELETE button ───────────────────────────────────
                _ActionButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete',
                  color: AppColors.error,
                  backgroundColor:
                      AppColors.error.withOpacity(0.08),
                  onTap: () => _deletePurchase(context),
                ),
              ],
            ),
          ),

          // ── Expanded items ───────────────────────────────────────────
          if (_expanded)
            itemsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => const SizedBox.shrink(),
              data: (items) => _ItemsTable(
                items: items,
                total: widget.purchase.overallTotal,
                purchaseId: widget.purchase.id,
                selectedDate: widget.selectedDate,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openEdit(BuildContext context) async {
    final items = await ref
        .read(databaseProvider)
        .purchaseItemsDao
        .getItemsForPurchase(widget.purchase.id);

    if (!context.mounted) return;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreatePurchaseScreen(
          purchaseToEdit: widget.purchase,
          itemsToEdit: items,
        ),
      ),
    );

    if (result == true) {
      // Invalidate provider so the list refreshes.
      ref.invalidate(
          purchasesByDateProvider(widget.selectedDate));
    }
  }

  Future<void> _deletePurchase(BuildContext context) async {
    final confirmed = await _showConfirmDialog(
      context,
      title: 'Delete Purchase',
      message:
          'Delete "${widget.purchase.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    final db = ref.read(databaseProvider);
    await db.purchaseItemsDao
        .deleteItemsForPurchase(widget.purchase.id);
    await db.purchasesDao.deletePurchase(widget.purchase.id);
    await db.logsDao.insertLog(
      action: 'Purchase deleted: ${widget.purchase.title}',
      entityType: 'purchase',
      entityId: widget.purchase.id,
    );
    ref.invalidate(
        purchasesByDateProvider(widget.selectedDate));
  }
}

// ── Items table ────────────────────────────────────────────────────────────

class _ItemsTable extends ConsumerWidget {
  const _ItemsTable({
    required this.items,
    required this.total,
    required this.purchaseId,
    required this.selectedDate,
  });

  final List<PurchaseItem> items;
  final double total;
  final int purchaseId;
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const Divider(height: 1, thickness: 1, color: Color.fromARGB(255, 223, 181, 181)),

        // Column headers
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFFFAFBFC),
          child: Row(
            children: const [
              SizedBox(width: 24, child: _MiniHead('N')),
              SizedBox(width: 8),
              Expanded(child: _MiniHead('Article')),
              SizedBox(width: 8),
              SizedBox(width: 38, child: _MiniHead('Qty')),
              SizedBox(width: 8),
              SizedBox(
                  width: 70,
                  child: _MiniHead('Price', right: true)),
              SizedBox(width: 8),
              SizedBox(
                  width: 75,
                  child: _MiniHead('Total', right: true)),
              SizedBox(width: 30),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color.fromARGB(255, 216, 71, 45)),

        // Item rows
        ...items.asMap().entries.map(
              (e) => _ItemRow(
                item: e.value,
                index: e.key + 1,
                purchaseId: purchaseId,
                selectedDate: selectedDate,
              ),
            ),

        // Summary total
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color.fromARGB(255, 217, 222, 236),
            borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(18)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${items.length} item${items.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  const Text(
                    'Total: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(total),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniHead extends StatelessWidget {
  const _MiniHead(this.label, {this.right = false});
  final String label;
  final bool right;

  @override
  Widget build(BuildContext context) => Text(
        label,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color.fromARGB(255, 125, 107, 128),
          letterSpacing: 0.5,
        ),
      );
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({
    required this.item,
    required this.index,
    required this.purchaseId,
    required this.selectedDate,
  });

  final PurchaseItem item;
  final int index;
  final int purchaseId;
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border:
            Border(top: BorderSide(color: Color.fromARGB(255, 245, 245, 245))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text('$index',
                style: const TextStyle(
                    color: Color.fromARGB(255, 233, 25, 25), fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.articleName,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: Color.fromARGB(255, 59, 59, 5)),
                  
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 38,
            child: Text(
              '×${item.quantity.toStringAsFixed(item.quantity == item.quantity.truncateToDouble() ? 0 : 1)}',
              style: const TextStyle(
                  color: Color.fromARGB(255, 206, 128, 64), fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 70,
            child: Text(
              AppFormatters.formatCurrency(item.purchasePrice),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, color: AppColors.accent),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 75,
            child: Text(
              AppFormatters.formatCurrency(item.totalPrice),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
                fontSize: 13,
              ),
            ),
          ),
          // Remove single item
          SizedBox(
            width: 30,
            child: GestureDetector(
              onTap: () => _removeItem(context, ref),
              child: Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(left: 8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.close_rounded,
                    size: 12, color: AppColors.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _removeItem(BuildContext context, WidgetRef ref) async {
    final confirmed = await _showConfirmDialog(
      context,
      title: 'Remove Item',
      message: 'Remove "${item.articleName}" from this purchase?',
      confirmLabel: 'Remove',
    );
    if (!confirmed) return;

    final db = ref.read(databaseProvider);

    // Read the current purchase BEFORE deleting so we have its title.
    final allPurchases = await db.purchasesDao.getAllPurchases();
    final currentPurchase = allPurchases.firstWhere(
      (p) => p.id == purchaseId,
      orElse: () => throw StateError('Purchase $purchaseId not found'),
    );

    // Delete the item.
    await db.purchaseItemsDao.deleteItem(item.id);

    // Recalculate total from remaining items.
    final remaining =
        await db.purchaseItemsDao.getItemsForPurchase(purchaseId);
    final newTotal = remaining.fold(0.0, (s, i) => s + i.totalPrice);

    // Update header — preserve the existing title.
    await db.purchasesDao.updatePurchaseHeader(
      id: purchaseId,
      title: currentPurchase.title,
      overallTotal: newTotal,
    );

    await db.logsDao.insertLog(
      action:
          'Item removed: ${item.articleName} from "${currentPurchase.title}"',
      entityType: 'purchase',
      entityId: purchaseId,
    );

    ref.invalidate(purchaseItemsProvider(purchaseId));
    ref.invalidate(purchasesByDateProvider(selectedDate));
  }
}

// Shared confirmation dialog helper.
Future<bool> _showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      content: Text(message,
          style: const TextStyle(color: AppColors.textSecondary)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

// ── Action button ──────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
