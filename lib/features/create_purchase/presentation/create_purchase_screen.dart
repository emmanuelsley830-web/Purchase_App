import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/database/app_database.dart';
import '../providers/create_purchase_provider.dart';

class CreatePurchaseScreen extends ConsumerStatefulWidget {
  /// Pass [purchaseToEdit] and [itemsToEdit] to open in EDIT mode.
  const CreatePurchaseScreen({
    super.key,
    this.purchaseToEdit,
    this.itemsToEdit,
  });

  final Purchase? purchaseToEdit;
  final List<PurchaseItem>? itemsToEdit;

  @override
  ConsumerState<CreatePurchaseScreen> createState() =>
      _CreatePurchaseScreenState();
}

class _CreatePurchaseScreenState extends ConsumerState<CreatePurchaseScreen> {
  final _titleController = TextEditingController();
  bool _titleInitialized = false;

  @override
  void initState() {
    super.initState();
    // Load edit data AFTER the first frame so the provider is ready.
    if (widget.purchaseToEdit != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(createPurchaseProvider.notifier).loadForEdit(
              purchase: widget.purchaseToEdit!,
              items: widget.itemsToEdit ?? [],
            );
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createPurchaseProvider);
    final notifier = ref.read(createPurchaseProvider.notifier);

    // Sync title controller once (handles edit pre-fill).
    if (!_titleInitialized && state.title.isNotEmpty) {
      _titleController.text = state.title;
      _titleController.selection = TextSelection.collapsed(
        offset: _titleController.text.length,
      );
      _titleInitialized = true;
    }

    // Success feedback.
    ref.listen<CreatePurchaseState>(createPurchaseProvider, (_, next) {
      if (next.saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.isEditMode
                  ? 'Purchase updated successfully!'
                  : 'Purchase saved successfully!',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        notifier.clearSaved();
        if (state.isEditMode) Navigator.of(context).pop(true);
      }
    });

    final now = DateTime.now();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 190, 190, 190),
      body: Column(
        children: [
          // ── Gradient header ────────────────────────────────────────────
          _Header(
            isEditMode: state.isEditMode,
            titleController: _titleController,
            onTitleChanged: notifier.setTitle,
            date: widget.purchaseToEdit?.date ?? now,
            onBack: () => Navigator.of(context).pop(),
            hasError: state.error != null &&
                state.error!.contains('title'),
          ),

          // ── Validation error banner ────────────────────────────────────
          if (state.error != null)
            _ErrorBanner(message: state.error!),

          // ── Column headers ─────────────────────────────────────────────
          _TableHeader(),

          // ── Item rows ──────────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              itemCount: state.rows.length,
              itemBuilder: (context, index) {
                final row = state.rows[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PurchaseRowWidget(
                    index: index,
                    row: row,
                    onArticleChanged: (v) =>
                        notifier.updateRow(row.localId, articleName: v),
                    onQtyChanged: (v) =>
                        notifier.updateRow(row.localId, quantity: v),
                    onPriceChanged: (v) =>
                        notifier.updateRow(row.localId, purchasePrice: v),
                    onDelete: () => notifier.deleteRow(row.localId),
                  ),
                );
              },
            ),
          ),

          // ── Footer ────────────────────────────────────────────────────
          _Footer(
            overallTotal: state.overallTotal,
            isSaving: state.isSaving,
            isEditMode: state.isEditMode,
            onAddRow: notifier.addRow,
            onSave: notifier.savePurchase,
          ),
        ],
      ),
    );
  }
}

// ── Header widget ─────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.isEditMode,
    required this.titleController,
    required this.onTitleChanged,
    required this.date,
    required this.onBack,
    required this.hasError,
  });

  final bool isEditMode;
  final TextEditingController titleController;
  final ValueChanged<String> onTitleChanged;
  final DateTime date;
  final VoidCallback onBack;
  final bool hasError;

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
              // App bar row
              Row(
                children: [
                  GestureDetector(
                    onTap: onBack,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditMode ? 'Edit Purchase' : 'New Purchase',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Title input
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(hasError ? 0.08 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasError
                        ? AppColors.error.withOpacity(0.8)
                        : Colors.white.withOpacity(0.2),
                    width: hasError ? 1.5 : 1,
                  ),
                ),
                child: TextField(
                  controller: titleController,
                  onChanged: onTitleChanged,
                  style: const TextStyle(
                    color: Color.fromARGB(255, 253, 250, 250),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Purchase title  (e.g. Laptop Purchase)',
                    hintStyle: TextStyle(
                      color: const Color.fromARGB(255, 250, 249, 249).withOpacity(0.45),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    prefixIcon: Icon(
                      Icons.label_outline_rounded,
                      color: Colors.white.withOpacity(0.6),
                      size: 20,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
              ),

              const SizedBox(height: 10),

              // Date — small & subtle below title
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: Colors.white.withOpacity(0.55),
                    size: 13,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppFormatters.formatDate(date),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.gold.withOpacity(0.4), width: 1),
                    ),
                    child: Text(
                      isEditMode ? 'EDITING' : 'NEW PURCHASE',
                      style: TextStyle(
                        color: AppColors.gold.withOpacity(0.9),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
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

// ── Table column headers ──────────────────────────────────────────────────

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromARGB(255, 243, 241, 240),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: const [
          SizedBox(width: 28, child: _ColHead('N')),
          SizedBox(width: 8),
          Expanded(flex: 3, child: _ColHead('Article Name')),
          SizedBox(width: 8),
          SizedBox(width: 58, child: _ColHead('Qty')),
          SizedBox(width: 8),
          SizedBox(width: 80, child: _ColHead('Price')),
          SizedBox(width: 8),
          SizedBox(width: 80, child: _ColHead('Total', right: true)),
          SizedBox(width: 30),
        ],
      ),
    );
  }
}

class _ColHead extends StatelessWidget {
  const _ColHead(this.label, {this.right = false});
  final String label;
  final bool right;

  @override
  Widget build(BuildContext context) => Text(
        label,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color.fromARGB(255, 128, 122, 107),
          letterSpacing: 0.3,
        ),
      );
}

// ── Purchase row widget ───────────────────────────────────────────────────

class _PurchaseRowWidget extends StatefulWidget {
  const _PurchaseRowWidget({
    required this.index,
    required this.row,
    required this.onArticleChanged,
    required this.onQtyChanged,
    required this.onPriceChanged,
    required this.onDelete,
  });

  final int index;
  final PurchaseRow row;
  final ValueChanged<String> onArticleChanged;
  final ValueChanged<double> onQtyChanged;
  final ValueChanged<double> onPriceChanged;
  final VoidCallback onDelete;

  @override
  State<_PurchaseRowWidget> createState() => _PurchaseRowWidgetState();
}

class _PurchaseRowWidgetState extends State<_PurchaseRowWidget> {
  late final TextEditingController _articleCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _articleCtrl = TextEditingController(text: widget.row.articleName);
    _qtyCtrl = TextEditingController(
      text: widget.row.quantity > 0 ? widget.row.quantity.toStringAsFixed(
          widget.row.quantity == widget.row.quantity.truncateToDouble() ? 0 : 2) : '',
    );
    _priceCtrl = TextEditingController(
      text: widget.row.purchasePrice > 0
          ? widget.row.purchasePrice.toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    _articleCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Row number
          SizedBox(
            width: 28,
            child: Text(
              '${widget.index + 1}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 199, 14, 14),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Article name
          Expanded(
            flex: 3,
            child: _RowField(
              controller: _articleCtrl,
              hint: 'Article name...',
              onChanged: widget.onArticleChanged,
            ),
          ),
          const SizedBox(width: 6),

          // Qty
          SizedBox(
            width: 58,
            child: _RowField(
              controller: _qtyCtrl,
              hint: '0',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => widget.onQtyChanged(double.tryParse(v) ?? 0),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 6),

          // Price
          SizedBox(
            width: 80,
            child: _RowField(
              controller: _priceCtrl,
              hint: '0.00',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              onChanged: (v) =>
                  widget.onPriceChanged(double.tryParse(v) ?? 0),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 6),

          // Total (computed)
          SizedBox(
            width: 80,
            child: Text(
              AppFormatters.formatCurrency(widget.row.total),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: Color.fromARGB(255, 32, 15, 96),
              ),
            ),
          ),

          // Delete button
          const SizedBox(width: 4),
          GestureDetector(
            onTap: widget.onDelete,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.close_rounded,
                  size: 15, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowField extends StatelessWidget {
  const _RowField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.textAlign = TextAlign.left,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textAlign: textAlign,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            fontSize: 12, color: Color.fromARGB(255, 252, 252, 252)),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        filled: true,
        fillColor: const Color.fromARGB(255, 172, 172, 171),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              const BorderSide(color: Color.fromARGB(255, 238, 83, 45), width: 1.5),
        ),
      ),
    );
  }
}

// ── Error banner ──────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.error.withOpacity(0.08),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.error, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  color: AppColors.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Footer ────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer({
    required this.overallTotal,
    required this.isSaving,
    required this.isEditMode,
    required this.onAddRow,
    required this.onSave,
  });

  final double overallTotal;
  final bool isSaving;
  final bool isEditMode;
  final VoidCallback onAddRow;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Total row
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.accent.withOpacity(0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Overall Total Purchase',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(overallTotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAddRow,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Row'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: AppColors.accent),
                      foregroundColor: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: isSaving ? null : onSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 146, 146, 168),
                      disabledBackgroundColor: Colors.grey.shade300,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            isEditMode
                                ? 'Update Purchase'
                                : 'Save Purchase',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
