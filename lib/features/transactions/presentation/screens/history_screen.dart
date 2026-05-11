import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../domain/category.dart';
import '../../domain/transaction.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/category_style.dart';
import 'categories_screen.dart';
import '../../../wallets/presentation/providers/wallet_provider.dart';
import '../../../wallets/domain/wallet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _searchQuery = '';
  String _filterType = 'all'; // all, income, expense
  double? _minAmount;
  double? _maxAmount;
  DateTimeRange? _dateRange;
  List<String> _selectedCategoryIds = [];

  @override
  Widget build(BuildContext context) {
    final transactionsState = ref.watch(transactionsProvider);
    final walletsState = ref.watch(walletsProvider);
    final wallets = walletsState.value ?? [];
    final categoriesState = ref.watch(categoriesProvider);
    final categories = categoriesState.value ?? [];

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Transaction History',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.appPrimaryTextColor,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CategoriesScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.appActionColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.category_rounded,
                          color: context.appOnActionColor,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          hintStyle: TextStyle(color: context.appHintTextColor, fontSize: 14),
                          prefixIcon: Icon(Icons.search, color: context.appHintTextColor),
                          filled: true,
                          fillColor: context.appControlColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _showFilterSheet(context, categories),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_minAmount != null || _maxAmount != null || _dateRange != null || _selectedCategoryIds.isNotEmpty)
                              ? context.appActionColor.withValues(alpha: 0.2)
                              : context.appControlColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: (_minAmount != null || _maxAmount != null || _dateRange != null || _selectedCategoryIds.isNotEmpty)
                                ? context.appActionColor
                                : Colors.transparent,
                          ),
                        ),
                        child: Icon(
                          Icons.filter_list_rounded,
                          color: (_minAmount != null || _maxAmount != null || _dateRange != null || _selectedCategoryIds.isNotEmpty)
                              ? context.appActionColor
                              : context.appPrimaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Filter chips
                Row(
                  children: [
                    _buildChip('All', 'all'),
                    const SizedBox(width: 8),
                    _buildChip('Income', 'income'),
                    const SizedBox(width: 8),
                    _buildChip('Expense', 'expense'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Transaction list
          Expanded(
            child: transactionsState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (transactions) {
                var filtered = _applyFilters(transactions, categories);
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: context.appBorderColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No transactions found',
                          style: TextStyle(
                            color: context.appHintTextColor,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return _buildGroupedList(filtered, wallets, categories);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, String type) {
    final isSelected = _filterType == type;
    final backgroundColor = isSelected
        ? context.appActionColor
        : context.appControlColor;
    final textColor = isSelected
        ? context.appOnActionColor
        : context.appSecondaryTextColor;
    return GestureDetector(
      onTap: () => setState(() => _filterType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  List<Transaction> _applyFilters(
    List<Transaction> transactions,
    List<Category> categories,
  ) {
    var result = transactions;

    // Type filter
    if (_filterType == 'income') {
      result = result.where((t) => t.type == TransactionType.income).toList();
    } else if (_filterType == 'expense') {
      result = result.where((t) => t.type == TransactionType.expense).toList();
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((t) {
        final notes = (t.notes ?? '').toLowerCase();
        final category = _categoryFor(t, categories);
        final categoryName = (category?.name ?? '').toLowerCase();
        return notes.contains(query) || categoryName.contains(query);
      }).toList();
    }

    // Advanced Filters
    if (_minAmount != null) {
      result = result.where((t) => t.amount >= _minAmount!).toList();
    }
    if (_maxAmount != null) {
      result = result.where((t) => t.amount <= _maxAmount!).toList();
    }
    if (_dateRange != null) {
      result = result.where((t) => t.date.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) && t.date.isBefore(_dateRange!.end.add(const Duration(days: 1)))).toList();
    }
    if (_selectedCategoryIds.isNotEmpty) {
      result = result.where((t) => _selectedCategoryIds.contains(t.categoryId)).toList();
    }

    return result;
  }

  void _showFilterSheet(BuildContext context, List<Category> categories) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24, left: 24, right: 24,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Advanced Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _minAmount = null;
                          _maxAmount = null;
                          _dateRange = null;
                          _selectedCategoryIds = [];
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Amount Range', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Min',
                          filled: true, fillColor: context.appControlColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        onChanged: (v) => _minAmount = double.tryParse(v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Max',
                          filled: true, fillColor: context.appControlColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        onChanged: (v) => _maxAmount = double.tryParse(v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Date Range', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_dateRange == null ? 'Select Dates' : '${DateFormat('dd MMM').format(_dateRange!.start)} - ${DateFormat('dd MMM').format(_dateRange!.end)}'),
                  trailing: const Icon(Icons.calendar_today_rounded),
                  onTap: () async {
                    final range = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime.now());
                    if (range != null) {
                      setSheetState(() => _dateRange = range);
                      setState(() {});
                    }
                  },
                ),
                const SizedBox(height: 24),
                const Text('Categories', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: categories.map((c) {
                    final isSelected = _selectedCategoryIds.contains(c.id);
                    return FilterChip(
                      label: Text(c.name, style: TextStyle(fontSize: 12, color: isSelected ? context.appOnActionColor : context.appPrimaryTextColor)),
                      selected: isSelected,
                      selectedColor: context.appActionColor,
                      onSelected: (selected) {
                        setSheetState(() {
                          if (selected) {
                            _selectedCategoryIds.add(c.id);
                          } else {
                            _selectedCategoryIds.remove(c.id);
                          }
                        });
                        setState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: context.appActionColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupedList(
    List<Transaction> transactions,
    List<Wallet> wallets,
    List<Category> categories,
  ) {
    // Group by date
    final Map<String, List<Transaction>> grouped = {};
    for (var t in transactions) {
      final key = DateFormat('dd MMMM yyyy').format(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 120, left: 24, right: 24),
        itemCount: grouped.length,
        itemBuilder: (context, index) {
          final dateKey = grouped.keys.elementAt(index);
          final items = grouped[dateKey]!;
          final dayTotal = items.fold<double>(0, (sum, t) {
            if (t.type == TransactionType.expense) return sum - t.amount;
            if (t.type == TransactionType.income) return sum + t.amount;
            return sum;
          });

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateKey,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.appMutedTextColor,
                            ),
                          ),
                          Text(
                            '${dayTotal >= 0 ? '+' : ''}${CurrencyFormatter.formatRupiah(dayTotal.abs())}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: dayTotal >= 0 ? Colors.green : Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...items.map((t) => _buildItem(t, wallets, categories)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildItem(
    Transaction t,
    List<Wallet> wallets,
    List<Category> categories,
  ) {
    final matchingWallets = wallets.where((w) => w.id == t.walletId);
    final walletName = matchingWallets.isNotEmpty
        ? matchingWallets.first.name
        : 'Unknown';
    final category = _categoryFor(t, categories);
    final isExpense = t.type == TransactionType.expense;
    final isIncome = t.type == TransactionType.income;
    final color = category != null
        ? CategoryStyle.colorFor(category.colorValue)
        : isExpense
        ? Colors.redAccent
        : isIncome
        ? Colors.green
        : Colors.blueGrey;
    final icon = category != null
        ? CategoryStyle.iconFor(category.iconCode)
        : isExpense
        ? Icons.arrow_upward
        : isIncome
        ? Icons.arrow_downward
        : Icons.swap_horiz_rounded;
    final title = category?.name ?? (t.notes ?? 'Transaction');
    final notes = t.notes;
    final notesSuffix = notes == null || notes == 'No notes' ? '' : ' - $notes';
    final amountPrefix = isExpense
        ? '-'
        : isIncome
        ? '+'
        : '';

    return Dismissible(
      key: Key(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(transactionsProvider.notifier).deleteTransaction(t.id);
        context.showToast(
          message: context.tr('transaction_deleted_success'),
          type: ToastType.error,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.appSurfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.appBorderColor),
          boxShadow: context.appSoftShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.appPrimaryTextColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$walletName - ${DateFormat('HH:mm').format(t.date)}$notesSuffix',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.appHintTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$amountPrefix${CurrencyFormatter.formatRupiah(t.amount)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isExpense
                    ? Colors.redAccent
                    : isIncome
                    ? Colors.green
                    : Colors.blueGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Category? _categoryFor(Transaction transaction, List<Category> categories) {
    if (transaction.categoryId == null) return null;
    for (final category in categories) {
      if (category.id == transaction.categoryId) return category;
    }
    return null;
  }
}
