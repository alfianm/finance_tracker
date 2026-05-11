import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/recurring_transaction_provider.dart';
import '../providers/category_provider.dart';
import '../utils/category_style.dart';
import '../../../wallets/presentation/providers/wallet_provider.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../domain/recurring_transaction.dart';

class RecurringTransactionsScreen extends ConsumerWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringState = ref.watch(recurringTransactionsProvider);

    return Scaffold(
      backgroundColor: context.appBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Recurring Transactions',
          style: TextStyle(
            color: context.appPrimaryTextColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.appPrimaryTextColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: recurringState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.autorenew_rounded, size: 64, color: context.appBorderColor),
                  const SizedBox(height: 16),
                  Text(
                    'No recurring transactions set',
                    style: TextStyle(color: context.appHintTextColor),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              return _buildRecurringItem(context, ref, item);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRecurringSheet(context),
        backgroundColor: context.appActionColor,
        label: const Text('Add New'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRecurringItem(BuildContext context, WidgetRef ref, RecurringTransaction item) {
    final categories = ref.watch(categoriesProvider).value ?? [];
    final category = categories.firstWhere(
      (c) => c.id == item.categoryId,
      orElse: () => categories.first,
    );

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(recurringTransactionsProvider.notifier).deleteRecurring(item.id);
        context.showToast(
          message: context.tr('recurring_deleted_success'),
          type: ToastType.error,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.appSurfaceColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.appBorderColor),
          boxShadow: context.appSoftShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: CategoryStyle.colorFor(category.colorValue).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                CategoryStyle.iconFor(category.iconCode),
                color: CategoryStyle.colorFor(category.colorValue),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.notes ?? category.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.appPrimaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.autorenew_rounded, size: 14, color: context.appMutedTextColor),
                      const SizedBox(width: 4),
                      Text(
                        'Every ${item.frequency.name}',
                        style: TextStyle(fontSize: 12, color: context.appMutedTextColor),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.calendar_today_rounded, size: 14, color: context.appMutedTextColor),
                      const SizedBox(width: 4),
                      Text(
                        'Next: ${DateFormat('dd MMM').format(item.nextExecutionDate)}',
                        style: TextStyle(fontSize: 12, color: context.appMutedTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              CurrencyFormatter.formatRupiah(item.amount),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: context.appPrimaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRecurringSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddRecurringSheet(),
    );
  }
}

class _AddRecurringSheet extends ConsumerStatefulWidget {
  const _AddRecurringSheet();

  @override
  ConsumerState<_AddRecurringSheet> createState() => _AddRecurringSheetState();
}

class _AddRecurringSheetState extends ConsumerState<_AddRecurringSheet> {
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedType = 'expense';
  String? _selectedWalletId;
  String? _selectedCategoryId;
  RecurringFrequency _selectedFrequency = RecurringFrequency.monthly;
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(walletsProvider).value ?? [];
    final categories = ref.watch(categoriesProvider).value ?? [];

    if (_selectedWalletId == null && wallets.isNotEmpty) {
      _selectedWalletId = wallets.first.id;
    }
    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      decoration: BoxDecoration(
        color: context.appBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Setup Recurring',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.appPrimaryTextColor,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 24),
            _buildDropdown<String>(
              label: 'Frequency',
              value: _selectedFrequency.name,
              items: RecurringFrequency.values.map((f) => f.name).toList(),
              onChanged: (v) => setState(() => _selectedFrequency = RecurringFrequency.values.firstWhere((e) => e.name == v)),
            ),
            const SizedBox(height: 16),
            _buildDropdown<String>(
              label: 'Wallet',
              value: _selectedWalletId,
              items: wallets.map((w) => w.id).toList(),
              itemLabels: wallets.map((w) => w.name).toList(),
              onChanged: (v) => setState(() => _selectedWalletId = v),
            ),
            const SizedBox(height: 16),
            _buildDropdown<String>(
              label: 'Category',
              value: _selectedCategoryId,
              items: categories.map((c) => c.id).toList(),
              itemLabels: categories.map((c) => c.name).toList(),
              onChanged: (v) => setState(() => _selectedCategoryId = v),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                hintText: 'Notes (e.g. Netflix Subscription)',
                filled: true,
                fillColor: context.appControlColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  if (amount > 0 && _selectedWalletId != null) {
                    await ref.read(recurringTransactionsProvider.notifier).addRecurringTransaction(
                          frequency: _selectedFrequency,
                          amount: amount,
                          walletId: _selectedWalletId!,
                          typeName: _selectedType,
                          categoryId: _selectedCategoryId,
                          notes: _notesController.text,
                          startDate: _selectedDate,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        context.showToast(
                          message: context.tr('recurring_added_success'),
                        );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appActionColor,
                  foregroundColor: context.appOnActionColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Confirm Recurring', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    List<String>? itemLabels,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: context.appControlColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              items: List.generate(items.length, (i) {
                return DropdownMenuItem<T>(
                  value: items[i],
                  child: Text(itemLabels != null ? itemLabels[i] : items[i].toString()),
                );
              }),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
