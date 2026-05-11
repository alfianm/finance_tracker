import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../reports/data/report_export_service.dart';
import '../../../transactions/domain/category.dart';
import '../../../transactions/domain/transaction.dart';
import '../../../transactions/presentation/utils/category_style.dart';
import '../providers/insights_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);

    return SafeArea(
      bottom: false,
      child: dashboardState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (state) {
          final now = DateTime.now();
          final currentMonthTransactions = state.allTransactions.where((t) {
            return t.date.year == now.year && t.date.month == now.month;
          }).toList();
          final monthIncome = _sumByType(
            currentMonthTransactions,
            TransactionType.income,
          );
          final monthExpense = _sumByType(
            currentMonthTransactions,
            TransactionType.expense,
          );
          final categoryBreakdown = _buildCategoryBreakdown(
            currentMonthTransactions,
            state.categories,
          );
          final monthlyComparison = _buildMonthlyComparison(
            state.allTransactions,
          );
          final budgetStatuses = _buildBudgetStatuses(
            currentMonthTransactions,
            state.categories,
          );
          final insights = ref.watch(insightsProvider);

          return ListView(
            padding: const EdgeInsets.only(
              left: 24,
              right: 24,
              top: 16,
              bottom: 120,
            ),
            children: [
              _buildHeader(context, state),
              const SizedBox(height: 24),
              _buildInsightsCard(context, insights),
              const SizedBox(height: 24),
              _buildSummaryRow(context, monthIncome, monthExpense),
              const SizedBox(height: 24),
              _buildBudgetCard(context, budgetStatuses),
              const SizedBox(height: 24),
              _buildExpensePieCard(context, categoryBreakdown, monthExpense),
              const SizedBox(height: 24),
              _buildMonthlyComparisonCard(context, monthlyComparison),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DashboardState state) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analytics',
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Monthly income and spending insight',
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Tooltip(
          message: 'Export CSV',
          child: GestureDetector(
            onTap: () => _exportCsv(context, state),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: context.appActionColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.file_download_outlined,
                color: context.appOnActionColor,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportCsv(BuildContext context, DashboardState state) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final destination = await ReportExportService.exportTransactionsCsv(
        transactions: state.allTransactions,
        categories: state.categories,
        wallets: state.wallets,
      );

      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('CSV exported: $destination'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Export failed: $error'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget _buildInsightsCard(BuildContext context, List<Insight> insights) {
    if (insights.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.appActionColor.withValues(alpha: 0.1),
            context.appActionColor.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appActionColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: context.appActionColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Smart Insights',
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.map((insight) {
            Color iconColor;
            IconData icon;
            if (insight.type == 'warning') {
              iconColor = Colors.orange;
              icon = Icons.warning_amber_rounded;
            } else if (insight.type == 'positive') {
              iconColor = Colors.green;
              icon = Icons.check_circle_outline;
            } else {
              iconColor = context.appActionColor;
              icon = Icons.lightbulb_outline;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: iconColor, size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insight.title,
                          style: TextStyle(
                            color: context.appPrimaryTextColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          insight.description,
                          style: TextStyle(
                            color: context.appMutedTextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, double income, double expense) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryTile(
            context,
            label: 'Income',
            value: CurrencyFormatter.formatShortRupiah(income),
            icon: Icons.arrow_downward_rounded,
            color: const Color(0xFF16A34A),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryTile(
            context,
            label: 'Expense',
            value: CurrencyFormatter.formatShortRupiah(expense),
            icon: Icons.arrow_upward_rounded,
            color: const Color(0xFFE53935),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryTile(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: TextStyle(
              color: context.appMutedTextColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.appPrimaryTextColor,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, List<_BudgetStatus> budgets) {
    final totalBudget = budgets.fold<double>(
      0,
      (sum, item) => sum + item.limit,
    );
    final totalSpent = budgets.fold<double>(0, (sum, item) => sum + item.spent);
    final hasOverLimit = budgets.any((item) => item.isOverLimit);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardTitle(
            context,
            title: 'Monthly Budget',
            subtitle: budgets.isEmpty
                ? 'Set limits from Categories'
                : '${CurrencyFormatter.formatShortRupiah(totalSpent)} of ${CurrencyFormatter.formatShortRupiah(totalBudget)} used',
          ),
          const SizedBox(height: 18),
          if (budgets.isEmpty)
            _buildEmptyChart(
              context,
              icon: Icons.savings_rounded,
              label: 'No category budget yet',
            )
          else ...[
            if (hasOverLimit) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.appDangerSurfaceColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'One or more category budgets are over limit.',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ...budgets.map((budget) => _buildBudgetRow(context, budget)),
          ],
        ],
      ),
    );
  }

  Widget _buildBudgetRow(BuildContext context, _BudgetStatus budget) {
    final progressValue = budget.progress > 1 ? 1.0 : budget.progress;
    final statusColor = budget.isOverLimit ? Colors.redAccent : budget.color;
    final remainingLabel = budget.isOverLimit
        ? '${CurrencyFormatter.formatShortRupiah(budget.spent - budget.limit)} over'
        : '${CurrencyFormatter.formatShortRupiah(budget.remaining)} left';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(budget.icon, color: statusColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      remainingLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(budget.progress * 100).round()}%',
                style: TextStyle(
                  color: statusColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progressValue,
              backgroundColor: context.appBorderColor,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                CurrencyFormatter.formatShortRupiah(budget.spent),
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                CurrencyFormatter.formatShortRupiah(budget.limit),
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpensePieCard(
    BuildContext context,
    List<_CategoryExpense> breakdown,
    double totalExpense,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardTitle(
            context,
            title: 'Expense by Category',
            subtitle: DateFormat('MMMM yyyy').format(DateTime.now()),
          ),
          const SizedBox(height: 22),
          if (breakdown.isEmpty)
            _buildEmptyChart(
              context,
              icon: Icons.donut_large_rounded,
              label: 'No expense data this month',
            )
          else ...[
            SizedBox(
              height: 210,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 54,
                  sectionsSpace: 3,
                  startDegreeOffset: -90,
                  sections: breakdown.map((item) {
                    final percent = totalExpense == 0
                        ? 0.0
                        : (item.amount / totalExpense) * 100;
                    return PieChartSectionData(
                      value: item.amount,
                      color: item.color,
                      radius: 58,
                      title: percent >= 8 ? '${percent.round()}%' : '',
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ...breakdown.take(5).map((item) {
              final percent = totalExpense == 0
                  ? 0.0
                  : (item.amount / totalExpense) * 100;
              return _buildCategoryRow(context, item, percent);
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryRow(
    BuildContext context,
    _CategoryExpense item,
    double percent,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(item.icon, color: item.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appPrimaryTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${percent.toStringAsFixed(1)}% of expenses',
                  style: TextStyle(
                    color: context.appHintTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyFormatter.formatShortRupiah(item.amount),
            style: TextStyle(
              color: context.appPrimaryTextColor,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyComparisonCard(
    BuildContext context,
    List<_MonthlyComparison> months,
  ) {
    final maxValue = months.fold<double>(0, (max, item) {
      final localMax = item.income > item.expense ? item.income : item.expense;
      return localMax > max ? localMax : max;
    });
    final chartMaxY = maxValue == 0 ? 100.0 : maxValue * 1.25;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardTitle(
            context,
            title: 'Monthly Comparison',
            subtitle: 'Income vs expense, last 6 months',
          ),
          const SizedBox(height: 20),
          _buildChartLegend(context),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: maxValue == 0
                ? _buildEmptyChart(
                    context,
                    icon: Icons.bar_chart_rounded,
                    label: 'No monthly data yet',
                  )
                : BarChart(
                    BarChartData(
                      minY: 0,
                      maxY: chartMaxY,
                      alignment: BarChartAlignment.spaceBetween,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: chartMaxY / 4,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: context.appGridLineColor,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 42,
                            interval: chartMaxY / 4,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) return const SizedBox.shrink();
                              return Text(
                                CurrencyFormatter.formatShortRupiah(value),
                                style: TextStyle(
                                  color: context.appHintTextColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= months.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  months[index].label,
                                  style: TextStyle(
                                    color: context.appMutedTextColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: months.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        return BarChartGroupData(
                          x: index,
                          barsSpace: 5,
                          barRods: [
                            BarChartRodData(
                              toY: item.income,
                              width: 9,
                              borderRadius: BorderRadius.circular(4),
                              color: const Color(0xFF16A34A),
                            ),
                            BarChartRodData(
                              toY: item.expense,
                              width: 9,
                              borderRadius: BorderRadius.circular(4),
                              color: const Color(0xFFE53935),
                            ),
                          ],
                        );
                      }).toList(),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final label = rodIndex == 0 ? 'Income' : 'Expense';
                            return BarTooltipItem(
                              '$label\n${CurrencyFormatter.formatRupiah(rod.toY)}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardTitle(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: context.appHintTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChartLegend(BuildContext context) {
    return Row(
      children: [
        _buildLegendItem(context, 'Income', const Color(0xFF16A34A)),
        const SizedBox(width: 18),
        _buildLegendItem(context, 'Expense', const Color(0xFFE53935)),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: context.appMutedTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyChart(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      height: 180,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.appControlColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.appBorderColor, size: 42),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: context.appHintTextColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  double _sumByType(List<Transaction> transactions, TransactionType type) {
    return transactions
        .where((transaction) => transaction.type == type)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);
  }

  List<_CategoryExpense> _buildCategoryBreakdown(
    List<Transaction> transactions,
    List<Category> categories,
  ) {
    final totalsByCategory = <String, double>{};
    for (final transaction in transactions) {
      if (transaction.type != TransactionType.expense) continue;
      final key = transaction.categoryId ?? 'uncategorized';
      totalsByCategory[key] = (totalsByCategory[key] ?? 0) + transaction.amount;
    }

    final result = totalsByCategory.entries.map((entry) {
      final category = _categoryFor(entry.key, categories);
      return _CategoryExpense(
        id: entry.key,
        name: category?.name ?? 'Uncategorized',
        amount: entry.value,
        color: CategoryStyle.colorFor(category?.colorValue),
        icon: CategoryStyle.iconFor(category?.iconCode),
      );
    }).toList();

    result.sort((a, b) => b.amount.compareTo(a.amount));
    return result;
  }

  List<_BudgetStatus> _buildBudgetStatuses(
    List<Transaction> transactions,
    List<Category> categories,
  ) {
    final spentByCategory = <String, double>{};
    for (final transaction in transactions) {
      if (transaction.type != TransactionType.expense ||
          transaction.categoryId == null) {
        continue;
      }
      spentByCategory[transaction.categoryId!] =
          (spentByCategory[transaction.categoryId!] ?? 0) + transaction.amount;
    }

    final budgets = categories
        .where((category) {
          return category.type == CategoryType.expense &&
              category.budgetLimit != null &&
              category.budgetLimit! > 0;
        })
        .map((category) {
          final spent = spentByCategory[category.id] ?? 0;
          final limit = category.budgetLimit!;
          return _BudgetStatus(
            id: category.id,
            name: category.name,
            spent: spent,
            limit: limit,
            color: CategoryStyle.colorFor(category.colorValue),
            icon: CategoryStyle.iconFor(category.iconCode),
          );
        })
        .toList();

    budgets.sort((a, b) => b.progress.compareTo(a.progress));
    return budgets;
  }

  List<_MonthlyComparison> _buildMonthlyComparison(
    List<Transaction> transactions,
  ) {
    final now = DateTime.now();
    final months = List.generate(6, (index) {
      final monthDate = DateTime(now.year, now.month - (5 - index));
      return _MonthlyComparison(
        year: monthDate.year,
        month: monthDate.month,
        label: DateFormat('MMM').format(monthDate),
      );
    });

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.transfer) continue;
      final index = months.indexWhere((item) {
        return item.year == transaction.date.year &&
            item.month == transaction.date.month;
      });
      if (index == -1) continue;

      final item = months[index];
      if (transaction.type == TransactionType.income) {
        months[index] = item.copyWith(income: item.income + transaction.amount);
      } else if (transaction.type == TransactionType.expense) {
        months[index] = item.copyWith(
          expense: item.expense + transaction.amount,
        );
      }
    }

    return months;
  }

  Category? _categoryFor(String categoryId, List<Category> categories) {
    for (final category in categories) {
      if (category.id == categoryId) return category;
    }
    return null;
  }
}

class _CategoryExpense {
  final String id;
  final String name;
  final double amount;
  final Color color;
  final IconData icon;

  const _CategoryExpense({
    required this.id,
    required this.name,
    required this.amount,
    required this.color,
    required this.icon,
  });
}

class _BudgetStatus {
  final String id;
  final String name;
  final double spent;
  final double limit;
  final Color color;
  final IconData icon;

  const _BudgetStatus({
    required this.id,
    required this.name,
    required this.spent,
    required this.limit,
    required this.color,
    required this.icon,
  });

  double get remaining => limit - spent > 0 ? limit - spent : 0;

  double get progress => limit == 0 ? 0 : spent / limit;

  bool get isOverLimit => spent > limit;
}

class _MonthlyComparison {
  final int year;
  final int month;
  final String label;
  final double income;
  final double expense;

  const _MonthlyComparison({
    required this.year,
    required this.month,
    required this.label,
    this.income = 0,
    this.expense = 0,
  });

  _MonthlyComparison copyWith({double? income, double? expense}) {
    return _MonthlyComparison(
      year: year,
      month: month,
      label: label,
      income: income ?? this.income,
      expense: expense ?? this.expense,
    );
  }
}
