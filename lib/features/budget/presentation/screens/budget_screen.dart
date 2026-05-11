import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_tracker/core/theme/app_theme.dart';
import 'package:finance_tracker/core/l10n/locale_provider.dart';
import 'package:finance_tracker/core/utils/currency_formatter.dart';
import 'package:finance_tracker/core/utils/toast_helper.dart';
import 'package:finance_tracker/features/transactions/presentation/providers/category_provider.dart';
import 'package:finance_tracker/features/transactions/domain/category.dart';
import 'package:finance_tracker/features/budget/domain/budget_status.dart';
import 'package:finance_tracker/features/budget/presentation/providers/budget_provider.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetStatuses = ref.watch(budgetStatusProvider);
    final totalBudget = ref.watch(totalBudgetStatusProvider);

    return Scaffold(
      backgroundColor: context.appBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          context.tr('budget_title'),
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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: totalBudget != null
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildTotalBudgetCard(context, totalBudget),
                  )
                : const SizedBox(height: 24),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final status = budgetStatuses[index];
                  return _buildBudgetCard(context, ref, status);
                },
                childCount: budgetStatuses.length,
              ),
            ),
          ),
          if (budgetStatuses.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.pie_chart_outline, size: 64, color: context.appBorderColor),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('budget_no_budgets'),
                      style: TextStyle(color: context.appHintTextColor),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBudgetSheet(context, ref),
        backgroundColor: context.appActionColor,
        label: Text(context.tr('budget_add')),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTotalBudgetCard(BuildContext context, BudgetStatus status) {
    final isExceeded = status.isExceeded;
    final progressColor = isExceeded ? Colors.redAccent : context.appActionColor;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.appSurfaceColor,
            context.appElevatedSurfaceColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('budget_total_monthly'),
                style: TextStyle(color: context.appMutedTextColor, fontSize: 14),
              ),
              if (isExceeded)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(context.tr('budget_exceeded'), style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.formatRupiah(status.spent),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: context.appPrimaryTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ ${CurrencyFormatter.formatRupiah(status.limit)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: context.appHintTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: status.percentage.clamp(0.0, 1.0),
              backgroundColor: context.appControlColor,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isExceeded
                ? '${context.tr('budget_over_by')} ${CurrencyFormatter.formatRupiah(status.spent - status.limit)}'
                : '${CurrencyFormatter.formatRupiah(status.remaining)} ${context.tr('budget_left')}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isExceeded ? Colors.red : context.appMutedTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, WidgetRef ref, BudgetStatus status) {
    final cat = status.category;
    final isExceeded = status.isExceeded;
    final progressColor = isExceeded ? Colors.redAccent : Color(cat.colorValue ?? 0xFF1E88E5);

    return GestureDetector(
      onTap: () => _showEditBudgetSheet(context, ref, cat),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.appSurfaceColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.appBorderColor),
          boxShadow: context.appSoftShadow,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: progressColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.category_rounded,
                    color: progressColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.appPrimaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isExceeded
                            ? '${context.tr('budget_exceeded_by')} ${CurrencyFormatter.formatRupiah(status.spent - status.limit)}'
                            : '${CurrencyFormatter.formatRupiah(status.remaining)} ${context.tr('budget_remaining')}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isExceeded ? Colors.red : context.appMutedTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  CurrencyFormatter.formatRupiah(status.spent),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.appPrimaryTextColor,
                  ),
                ),
                Text(
                  'of ${CurrencyFormatter.formatRupiah(status.limit)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.appHintTextColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: status.percentage.clamp(0.0, 1.0),
                backgroundColor: context.appControlColor,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _BudgetFormSheet(),
    );
  }

  void _showEditBudgetSheet(BuildContext context, WidgetRef ref, Category category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BudgetFormSheet(category: category),
    );
  }
}

class _BudgetFormSheet extends ConsumerStatefulWidget {
  final Category? category;
  
  const _BudgetFormSheet({this.category});

  @override
  ConsumerState<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<_BudgetFormSheet> {
  final _amountController = TextEditingController();
  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _selectedCategory = widget.category;
      _amountController.text = widget.category!.budgetLimit?.toInt().toString() ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? [];
    final availableCategories = widget.category != null 
        ? [widget.category!] 
        : categories.where((c) => c.type == CategoryType.expense && (c.budgetLimit == null || c.budgetLimit == 0)).toList();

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
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 24),
            Text(widget.category == null ? context.tr('budget_set_new') : context.tr('budget_edit'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.appPrimaryTextColor)),
            const SizedBox(height: 24),
            if (widget.category == null) ...[
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                items: availableCategories.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                decoration: InputDecoration(
                  labelText: context.tr('budget_select_category'),
                  filled: true, fillColor: context.appControlColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              Text('Category: ${widget.category!.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
            ],
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0', border: InputBorder.none),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  if (amount > 0 && _selectedCategory != null) {
                    final updatedCategory = _selectedCategory!.copyWith(budgetLimit: amount);
                    await ref.read(categoriesProvider.notifier).updateCategory(updatedCategory);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    context.showToast(
                      message: widget.category == null 
                          ? context.tr('budget_added_success') 
                          : context.tr('budget_updated_success'),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: context.appActionColor, foregroundColor: context.appOnActionColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: Text(context.tr('budget_save'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            if (widget.category != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity, height: 56,
                child: TextButton(
                  onPressed: () async {
                    final updatedCategory = widget.category!.copyWith(clearBudgetLimit: true);
                    await ref.read(categoriesProvider.notifier).updateCategory(updatedCategory);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    context.showToast(
                      message: context.tr('budget_deleted_success'),
                      type: ToastType.error,
                    );
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: Text(context.tr('budget_remove')),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
