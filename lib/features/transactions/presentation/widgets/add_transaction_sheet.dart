import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../domain/category.dart';
import '../../domain/transaction.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/receipt_scanner_screen.dart';
import '../screens/categories_screen.dart';
import '../utils/category_style.dart';
import '../../../wallets/presentation/providers/wallet_provider.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/l10n/locale_provider.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key});

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  TransactionType _selectedType = TransactionType.expense;
  String? _selectedWalletId;
  String? _selectedCategoryId;
  String? _targetWalletId;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_amountController.text.isEmpty || _selectedWalletId == null) return;

    final amount = CurrencyInputFormatter.parse(_amountController.text);
    if (amount <= 0) return;

    if (_selectedType == TransactionType.transfer) {
      if (_targetWalletId == null || _targetWalletId == _selectedWalletId) {
        // Simple validation: must have target and cannot be same wallet
        return;
      }
    }

    ref
        .read(transactionsProvider.notifier)
        .addTransaction(
          type: _selectedType,
          amount: amount,
          walletId: _selectedWalletId!,
          categoryId: _selectedType == TransactionType.transfer
              ? null
              : _selectedCategoryId,
          targetWalletId: _selectedType == TransactionType.transfer
              ? _targetWalletId
              : null,
          notes: _notesController.text.isEmpty
              ? 'No notes'
              : _notesController.text,
        );

    Navigator.of(context).pop();
    context.showToast(
      message: _selectedType == TransactionType.transfer
          ? context.tr('transfer_success')
          : context.tr('transaction_added_success'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletsState = ref.watch(walletsProvider);
    final wallets = walletsState.value ?? [];
    final categoriesState = ref.watch(categoriesProvider);
    final categories = (categoriesState.value ?? []).where((category) {
      if (_selectedType == TransactionType.income) {
        return category.type == CategoryType.income;
      }
      if (_selectedType == TransactionType.expense) {
        return category.type == CategoryType.expense;
      }
      return false;
    }).toList();

    if (_selectedWalletId == null && wallets.isNotEmpty) {
      _selectedWalletId = wallets.first.id;
    }
    if (_targetWalletId == null && wallets.length > 1) {
      _targetWalletId = wallets.last.id;
    }
    if (_selectedType == TransactionType.transfer) {
      _selectedCategoryId = null;
    } else if (categories.isNotEmpty &&
        !categories.any((category) => category.id == _selectedCategoryId)) {
      _selectedCategoryId = categories.first.id;
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: context.appHandleColor,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 48), // balance for right icon
                Text(
                  'Add Transaction',
                  style: TextStyle(
                    color: context.appPrimaryTextColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.document_scanner_outlined, color: context.appActionColor),
                  tooltip: 'Scan Receipt',
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ReceiptScannerScreen()),
                    );
                    if (result != null && result is ScannedReceipt) {
                      setState(() {
                        _amountController.text = CurrencyInputFormatter.format(result.amount);
                        _notesController.text = result.notes;
                        _selectedType = TransactionType.expense;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            SegmentedButton<TransactionType>(
              style: SegmentedButton.styleFrom(
                backgroundColor: context.appSurfaceColor,
                foregroundColor: context.appMutedTextColor,
                selectedForegroundColor: context.appOnActionColor,
                selectedBackgroundColor: context.appActionColor,
                side: BorderSide(color: context.appBorderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              segments: [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(
                    'Expense',
                    style: TextStyle(
                      color: _selectedType == TransactionType.expense
                          ? context.appOnActionColor
                          : context.appSecondaryTextColor,
                    ),
                  ),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(
                    'Income',
                    style: TextStyle(
                      color: _selectedType == TransactionType.income
                          ? context.appOnActionColor
                          : context.appSecondaryTextColor,
                    ),
                  ),
                ),
                ButtonSegment(
                  value: TransactionType.transfer,
                  label: Text(
                    'Transfer',
                    style: TextStyle(
                      color: _selectedType == TransactionType.transfer
                          ? context.appOnActionColor
                          : context.appSecondaryTextColor,
                    ),
                  ),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<TransactionType> newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                  _selectedCategoryId = null;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: context.appPrimaryTextColor,
              ),
              inputFormatters: [CurrencyInputFormatter()],
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: TextStyle(color: context.appBorderColor),
                border: InputBorder.none,
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 4),
                  child: Text(
                    'Rp',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: context.appHintTextColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildDropdown(
              label: _selectedType == TransactionType.transfer
                  ? 'From Wallet'
                  : 'Wallet',
              value: _selectedWalletId,
              wallets: wallets,
              onChanged: (val) => setState(() => _selectedWalletId = val),
            ),
            if (_selectedType == TransactionType.transfer) ...[
              const SizedBox(height: 16),
              _buildDropdown(
                label: 'To Wallet',
                value: _targetWalletId,
                wallets: wallets,
                onChanged: (val) => setState(() => _targetWalletId = val),
              ),
            ],
            if (_selectedType != TransactionType.transfer) ...[
              const SizedBox(height: 16),
              _buildCategoryDropdown(
                categoriesState: categoriesState,
                categories: categories,
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              style: TextStyle(
                color: context.appPrimaryTextColor,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Notes / Source',
                hintStyle: TextStyle(color: context.appHintTextColor),
                filled: true,
                fillColor: context.appControlColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: context.appActionColor,
                foregroundColor: context.appOnActionColor,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _submit,
              child: const Text(
                'Save Transaction',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown({
    required AsyncValue<List<Category>> categoriesState,
    required List<Category> categories,
  }) {
    if (categoriesState.isLoading && categories.isEmpty) {
      return Container(
        height: 56,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: context.appControlColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'Loading categories...',
          style: TextStyle(color: context.appMutedTextColor),
        ),
      );
    }

    if (categoriesState.hasError) {
      return Container(
        height: 56,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: context.appDangerSurfaceColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Unable to load categories',
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final validValue =
        categories.any((category) => category.id == _selectedCategoryId)
        ? _selectedCategoryId
        : null;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: context.appControlColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: validValue,
                isExpanded: true,
                dropdownColor: context.appSurfaceColor,
                borderRadius: BorderRadius.circular(16),
                hint: Text(
                  categories.isEmpty ? 'No category' : 'Category',
                  style: TextStyle(color: context.appMutedTextColor),
                ),
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: context.appHintTextColor,
                ),
                items: categories.map((category) {
                  final color = CategoryStyle.colorFor(category.colorValue);
                  return DropdownMenuItem<String>(
                    value: category.id,
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            CategoryStyle.iconFor(category.iconCode),
                            color: color,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            category.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: context.appPrimaryTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) =>
                    setState(() => _selectedCategoryId = value),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: 'Manage categories',
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CategoriesScreen()),
              );
            },
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: context.appActionColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.tune_rounded,
                color: context.appOnActionColor,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List wallets,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: context.appControlColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: context.appSurfaceColor,
          borderRadius: BorderRadius.circular(16),
          hint: Text(label, style: TextStyle(color: context.appMutedTextColor)),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: context.appHintTextColor,
          ),
          items: wallets.map((w) {
            return DropdownMenuItem<String>(
              value: w.id,
              child: Text(
                w.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: context.appPrimaryTextColor,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
