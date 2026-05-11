import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../transactions/domain/category.dart';
import '../../../transactions/domain/transaction.dart';
import '../../../transactions/presentation/providers/transaction_provider.dart';
import '../../../transactions/presentation/utils/category_style.dart';
import '../../../security/presentation/providers/security_provider.dart';
import '../../../settings/presentation/providers/theme_mode_provider.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../transactions/presentation/providers/recurring_transaction_provider.dart';
import '../../../wallets/domain/wallet.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/spending_trend_chart.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final PageController _walletPageController = PageController(viewportFraction: 0.9);
  int _currentWalletIndex = 0;
  double _pageOffset = 0;

  @override
  void initState() {
    super.initState();
    _walletPageController.addListener(() {
      setState(() {
        _pageOffset = _walletPageController.page ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _walletPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Initialize recurring transactions check
    ref.watch(recurringTransactionsProvider);
    final dashboardState = ref.watch(dashboardProvider);

    return SafeArea(
      bottom: false,
      child: dashboardState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (state) {
          if (state.wallets.isEmpty) {
            _currentWalletIndex = 0;
          } else if (_currentWalletIndex >= state.wallets.length) {
            _currentWalletIndex = state.wallets.length - 1;
          }

          return ListView(
            padding: const EdgeInsets.only(
              top: 16,
              bottom: 120,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildHeader(),
              ),
              const SizedBox(height: 28),
              _buildWalletPager(state.wallets, state.categories),
              const SizedBox(height: 14),
              _buildDots(state.wallets.length),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTotalCapitalCard(state.totalBalance),
                    const SizedBox(height: 24),
                    SpendingTrendChart(transactions: state.allTransactions),
                    const SizedBox(height: 32),
                    Text(
                      'Recent transactions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: context.appMutedTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTransactionList(
                      state.recentTransactions,
                      state.wallets,
                      state.categories,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    final borderColor = context.appBorderColor;
    final surfaceColor = context.appSurfaceColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: surfaceColor, width: 3),
            boxShadow: context.appSoftShadow,
            gradient: const LinearGradient(
              colors: [Color(0xFF14B8A6), Color(0xFF2D6CDF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Text(
              'C',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back',
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Caspar',
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        _HeaderActionButton(
          tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          borderColor: borderColor,
          surfaceColor: surfaceColor,
          iconColor: context.appPrimaryTextColor,
          onPressed: () =>
              ref.read(themeModeProvider.notifier).toggleLightDark(),
        ),
        const SizedBox(width: 10),
        _HeaderActionButton(
          tooltip: 'Lock app',
          icon: Icons.lock_outline_rounded,
          borderColor: borderColor,
          surfaceColor: surfaceColor,
          iconColor: context.appPrimaryTextColor,
          onPressed: () => ref.read(securityProvider.notifier).lock(),
        ),
        const SizedBox(width: 10),
        _HeaderActionButton(
          tooltip: 'Settings',
          icon: Icons.settings_outlined,
          borderColor: borderColor,
          surfaceColor: surfaceColor,
          iconColor: context.appPrimaryTextColor,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWalletPager(List<Wallet> wallets, List<Category> categories) {
    if (wallets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: _buildEmptyWalletCard(),
      );
    }

    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: _walletPageController,
        itemCount: wallets.length,
        onPageChanged: (index) => setState(() => _currentWalletIndex = index),
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          double scale = 1.0;
          if (_pageOffset >= index - 1 && _pageOffset <= index + 1) {
            scale = 1.0 - (0.1 * (_pageOffset - index).abs());
          } else {
            scale = 0.9;
          }

          return Transform.scale(
            scale: scale,
            child: _buildMainCard(
              wallet: wallets[index],
              categories: categories,
              walletCount: wallets.length,
              index: index,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyWalletCard() {
    return Container(
      height: 188,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.appBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 32),
          const SizedBox(height: 12),
          Text(
            'No wallet available',
            style: TextStyle(
              color: context.appPrimaryTextColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Create a wallet from the Wallets tab.',
            style: TextStyle(color: context.appMutedTextColor, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard({
    required Wallet wallet,
    required List<Category> categories,
    required int walletCount,
    required int index,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF2D6CDF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D6CDF).withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            wallet.name,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Active wallet',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.58),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Wallet actions',
                icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
                color: context.appSurfaceColor,
                onSelected: (value) {
                  if (value == 'topup') {
                    _showAddMoneySheet(wallet, categories);
                  } else if (value == 'details') {
                    _showWalletDetailsSheet(wallet, categories);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'topup', child: Text(context.tr('wallet_transfer'))),
                  PopupMenuItem(
                    value: 'details',
                    child: Text(context.tr('wallet_edit')),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text(
            CurrencyFormatter.formatRupiah(wallet.balance, symbol: wallet.currencySymbol),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${index + 1} ${context.tr('of_label')} $walletCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddMoneySheet(wallet, categories),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF2D6CDF),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: Text(
                  context.tr('dashboard_quick_actions'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDots(int walletCount) {
    if (walletCount <= 1) {
      return const SizedBox(height: 8);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(walletCount, (index) {
        return _buildDot(index == _currentWalletIndex);
      }),
    );
  }

  Widget _buildDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 18 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? context.appActionColor : context.appBorderColor,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  void _showWalletDetailsSheet(Wallet wallet, List<Category> categories) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: context.appSurfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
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
              const SizedBox(height: 28),
              Align(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D6CDF).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Color(0xFF2D6CDF),
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                wallet.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                CurrencyFormatter.formatRupiah(wallet.balance, symbol: wallet.currencySymbol),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: wallet.balance >= 0
                      ? const Color(0xFF16A34A)
                      : Colors.redAccent,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appActionColor,
                  foregroundColor: context.appOnActionColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _showAddMoneySheet(wallet, categories);
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add money',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddMoneySheet(Wallet wallet, List<Category> categories) {
    final amountController = TextEditingController();
    final notesController = TextEditingController(
      text: 'Top up ${wallet.name}',
    );
    final incomeCategories = categories
        .where((category) => category.type == CategoryType.income)
        .toList();
    var selectedCategoryId = incomeCategories.isNotEmpty
        ? incomeCategories.first.id
        : null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: context.appSurfaceColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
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
                    const SizedBox(height: 28),
                    Text(
                      wallet.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appMutedTextColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add Money',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: amountController,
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
                    if (incomeCategories.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: context.appControlColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCategoryId,
                            isExpanded: true,
                            dropdownColor: context.appSurfaceColor,
                            borderRadius: BorderRadius.circular(16),
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              color: context.appHintTextColor,
                            ),
                            items: incomeCategories.map((category) {
                              final color = CategoryStyle.colorFor(
                                category.colorValue,
                              );
                              return DropdownMenuItem<String>(
                                value: category.id,
                                child: Row(
                                  children: [
                                    Icon(
                                      CategoryStyle.iconFor(category.iconCode),
                                      color: color,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        category.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: context.appPrimaryTextColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setModalState(() => selectedCategoryId = value);
                            },
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: notesController,
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Notes',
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
                    const SizedBox(height: 28),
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
                      onPressed: () async {
                        final amount = CurrencyInputFormatter.parse(
                          amountController.text,
                        );
                        if (amount <= 0) return;

                        await ref
                            .read(transactionsProvider.notifier)
                            .addTransaction(
                              type: TransactionType.income,
                              amount: amount,
                              walletId: wallet.id,
                              categoryId: selectedCategoryId,
                              notes: notesController.text.trim().isEmpty
                                  ? 'Top up ${wallet.name}'
                                  : notesController.text.trim(),
                            );

                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        context.showToast(
                          message: context.tr('topup_success'),
                        );
                      },
                      child: const Text(
                        'Save Income',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      amountController.dispose();
      notesController.dispose();
    });
  }

  Widget _buildTotalCapitalCard(double totalBalance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.currency_exchange,
              color: Colors.black,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total capital',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.formatShortRupiah(totalBalance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              Text('MoM', style: TextStyle(color: Colors.grey, fontSize: 13)),
              SizedBox(height: 4),
              Text(
                '0.0%',
                style: TextStyle(
                  color: Color(0xFF4CAF50),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(
    List<Transaction> transactions,
    List<Wallet> wallets,
    List<Category> categories,
  ) {
    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No transactions yet',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return AnimationLimiter(
      child: Column(
        children: AnimationConfiguration.toStaggeredList(
          duration: const Duration(milliseconds: 375),
          childAnimationBuilder: (widget) => SlideAnimation(
            verticalOffset: 50.0,
            child: FadeInAnimation(child: widget),
          ),
          children: transactions.map((t) {
            final matchingWallets = wallets.where((w) => w.id == t.walletId);
            final walletName = matchingWallets.isNotEmpty
                ? matchingWallets.first.name
                : 'Unknown';
            final category = _categoryFor(t, categories);

            final isExpense = t.type == TransactionType.expense;
            final isIncome = t.type == TransactionType.income;
            final prefix = isExpense
                ? '-'
                : isIncome
                    ? '+'
                    : '';
            final amountColor = isExpense
                ? context.appPrimaryTextColor
                : isIncome
                    ? Colors.green
                    : Colors.blueGrey;
            final categoryColor = category != null
                ? CategoryStyle.colorFor(category.colorValue)
                : isExpense
                    ? Colors.redAccent
                    : isIncome
                        ? Colors.green
                        : Colors.blueGrey;
            final icon = category != null
                ? CategoryStyle.iconFor(category.iconCode)
                : isExpense
                    ? Icons.shopping_bag
                    : isIncome
                        ? Icons.arrow_downward
                        : Icons.swap_horiz_rounded;
            final title = category?.name ?? (t.notes ?? 'Transaction');

            return _buildTransactionItem(
              iconWidget: Icon(icon, color: categoryColor, size: 24),
              name: title,
              bank: walletName,
              bankColor: Colors.blueAccent,
              time: DateFormat('dd MMM at hh:mm a').format(t.date),
              amount: '$prefix${CurrencyFormatter.formatRupiah(t.amount)}',
              amountColor: amountColor,
            );
          }).toList(),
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

  Widget _buildTransactionItem({
    required Widget iconWidget,
    required String name,
    required String bank,
    required Color bankColor,
    required String time,
    required String amount,
    required Color amountColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.appSurfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.appBorderColor),
              boxShadow: context.appSoftShadow,
            ),
            child: Center(child: iconWidget),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: context.appPrimaryTextColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: bankColor.withValues(alpha: 0.5),
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        bank,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: bankColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.appMutedTextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: amountColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color borderColor;
  final Color surfaceColor;
  final Color iconColor;
  final VoidCallback onPressed;

  const _HeaderActionButton({
    required this.tooltip,
    required this.icon,
    required this.borderColor,
    required this.surfaceColor,
    required this.iconColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: iconColor, size: 22),
        onPressed: onPressed,
      ),
    );
  }
}
