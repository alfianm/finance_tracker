import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../../savings/domain/savings_goal.dart';
import '../../../savings/presentation/providers/savings_goal_provider.dart';
import '../../domain/wallet.dart';
import '../providers/wallet_provider.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/l10n/locale_provider.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  static const Map<String, IconData> _goalIconOptions = {
    'savings': Icons.savings_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'home': Icons.home_rounded,
    'car': Icons.directions_car_rounded,
    'education': Icons.school_rounded,
    'gadget': Icons.devices_rounded,
    'gift': Icons.card_giftcard_rounded,
    'emergency': Icons.health_and_safety_rounded,
  };

  static const List<int> _goalColorOptions = [
    0xFF111827,
    0xFF1E88E5,
    0xFF00ACC1,
    0xFF43A047,
    0xFFFFB300,
    0xFFFF7043,
    0xFFD81B60,
    0xFF5E35B1,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletsState = ref.watch(walletsProvider);
    final savingsGoalsState = ref.watch(savingsGoalsProvider);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Wallets',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: context.appPrimaryTextColor,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showAddWalletDialog(context, ref),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.appActionColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.add,
                      color: context.appOnActionColor,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: walletsState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (wallets) {
                  if (wallets.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            size: 64,
                            color: context.appBorderColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No wallets yet',
                            style: TextStyle(color: context.appHintTextColor),
                          ),
                        ],
                      ),
                    );
                  }

                  final totalBalance = wallets.fold<double>(
                    0,
                    (s, w) => s + w.balance,
                  );

                  return ListView(
                    padding: const EdgeInsets.only(bottom: 120),
                    children: [
                      // Total balance card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1C1C1E), Color(0xFF2C2C2E)],
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Balance',
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              CurrencyFormatter.formatRupiah(totalBalance),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${wallets.length} accounts',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...wallets.map((w) => _buildWalletCard(context, ref, w)),
                      const SizedBox(height: 24),
                      _buildSavingsSection(context, ref, savingsGoalsState),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletCard(BuildContext context, WidgetRef ref, Wallet wallet) {
    final icons = {
      'cash': Icons.money,
      'bank': Icons.account_balance,
      'ewallet': Icons.phone_android,
    };
    final iconData = icons[wallet.iconCode] ?? Icons.account_balance_wallet;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.appControlColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(iconData, color: context.appPrimaryTextColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wallet.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.appPrimaryTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.formatRupiah(wallet.balance, symbol: wallet.currencySymbol),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: wallet.balance >= 0
                        ? Colors.green
                        : Colors.redAccent,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: context.appHintTextColor),
            onSelected: (value) {
              if (value == 'edit') {
                _showEditWalletDialog(context, ref, wallet);
              } else if (value == 'delete') {
                _showDeleteConfirmation(context, ref, wallet);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<SavingsGoal>> goalsState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Savings Goals',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: context.appPrimaryTextColor,
                ),
              ),
            ),
            Tooltip(
              message: 'Add savings goal',
              child: GestureDetector(
                onTap: () => _showGoalSheet(context, ref),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: context.appActionColor,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.add,
                    color: context.appOnActionColor,
                    size: 19,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        goalsState.when(
          loading: () => _buildSavingsPlaceholder(context, 'Loading goals...'),
          error: (error, _) =>
              _buildSavingsPlaceholder(context, 'Error: $error'),
          data: (goals) {
            if (goals.isEmpty) {
              return _buildEmptySavingsCard(context, ref);
            }
            return Column(
              children: goals
                  .map((goal) => _buildSavingsGoalCard(context, ref, goal))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSavingsPlaceholder(BuildContext context, String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appBorderColor),
      ),
      child: Text(label, style: TextStyle(color: context.appMutedTextColor)),
    );
  }

  Widget _buildEmptySavingsCard(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showGoalSheet(context, ref),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.appSurfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.appBorderColor),
        ),
        child: Column(
          children: [
            Icon(
              Icons.savings_rounded,
              color: context.appBorderColor,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              'No savings goals yet',
              style: TextStyle(
                color: context.appPrimaryTextColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Create a goal for your next dream.',
              style: TextStyle(color: context.appMutedTextColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsGoalCard(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) {
    final color = _goalColor(goal.colorValue);
    final progress = goal.progress > 1 ? 1.0 : goal.progress;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(_goalIcon(goal.iconCode), color: color, size: 23),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      goal.isCompleted
                          ? 'Goal completed'
                          : '${CurrencyFormatter.formatShortRupiah(goal.remaining)} left',
                      style: TextStyle(
                        color: goal.isCompleted ? Colors.green : color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: context.appHintTextColor),
                onSelected: (value) {
                  if (value == 'add') {
                    _showContributionSheet(context, ref, goal);
                  } else if (value == 'edit') {
                    _showGoalSheet(context, ref, goal: goal);
                  } else if (value == 'delete') {
                    _showDeleteGoalConfirmation(context, ref, goal);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'add', child: Text('Add savings')),
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              backgroundColor: context.appBorderColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                goal.isCompleted ? Colors.green : color,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                CurrencyFormatter.formatShortRupiah(goal.savedAmount),
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${(goal.progress * 100).round()}%',
                style: TextStyle(
                  color: goal.isCompleted ? Colors.green : color,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                CurrencyFormatter.formatShortRupiah(goal.targetAmount),
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (goal.targetDate != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.flag_rounded,
                  size: 14,
                  color: context.appHintTextColor,
                ),
                const SizedBox(width: 6),
                Text(
                  DateFormat('dd MMM yyyy').format(goal.targetDate!),
                  style: TextStyle(
                    color: context.appMutedTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showGoalSheet(
    BuildContext context,
    WidgetRef ref, {
    SavingsGoal? goal,
  }) {
    final nameController = TextEditingController(text: goal?.name ?? '');
    final targetController = TextEditingController(
      text: goal == null
          ? ''
          : NumberFormat.decimalPattern(
              'id_ID',
            ).format(goal.targetAmount.round()),
    );
    final savedController = TextEditingController(
      text: goal == null || goal.savedAmount == 0
          ? ''
          : NumberFormat.decimalPattern(
              'id_ID',
            ).format(goal.savedAmount.round()),
    );
    var selectedIcon = goal?.iconCode ?? 'savings';
    var selectedColor = goal?.colorValue ?? 0xFF1E88E5;
    var selectedDate = goal?.targetDate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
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
                      goal == null ? 'New Savings Goal' : 'Edit Savings Goal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: context.appPrimaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _sheetInputDecoration(
                        context,
                        hint: 'Goal name (e.g. Japan Trip)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: targetController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [CurrencyInputFormatter()],
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _sheetInputDecoration(
                        context,
                        hint: 'Target Amount',
                        prefix: 'Rp',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: savedController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [CurrencyInputFormatter()],
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _sheetInputDecoration(
                        context,
                        hint: 'Current Saved Amount',
                        prefix: 'Rp',
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate:
                              selectedDate ??
                              DateTime.now().add(const Duration(days: 30)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 3650),
                          ),
                        );
                        if (picked == null) return;
                        setModalState(() => selectedDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: context.appControlColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: context.appMutedTextColor,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selectedDate == null
                                    ? 'Target date (optional)'
                                    : DateFormat(
                                        'dd MMM yyyy',
                                      ).format(selectedDate!),
                                style: TextStyle(
                                  color: selectedDate == null
                                      ? context.appHintTextColor
                                      : context.appPrimaryTextColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (selectedDate != null)
                              GestureDetector(
                                onTap: () => setModalState(() {
                                  selectedDate = null;
                                }),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: context.appMutedTextColor,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Icon',
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _goalIconOptions.entries.map((entry) {
                        return _buildGoalIconOption(
                          context,
                          iconCode: entry.key,
                          isSelected: selectedIcon == entry.key,
                          color: Color(selectedColor),
                          onTap: () => setModalState(() {
                            selectedIcon = entry.key;
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Color',
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _goalColorOptions.map((colorValue) {
                        return _buildGoalColorOption(
                          context,
                          colorValue: colorValue,
                          isSelected: selectedColor == colorValue,
                          onTap: () => setModalState(() {
                            selectedColor = colorValue;
                          }),
                        );
                      }).toList(),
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
                      onPressed: () {
                        final name = nameController.text.trim();
                        final target = CurrencyInputFormatter.parse(
                          targetController.text,
                        );
                        final saved = CurrencyInputFormatter.parse(
                          savedController.text,
                        );
                        if (name.isEmpty || target <= 0) return;

                        if (goal == null) {
                          ref
                              .read(savingsGoalsProvider.notifier)
                              .addGoal(
                                name: name,
                                targetAmount: target,
                                savedAmount: saved,
                                targetDate: selectedDate,
                                iconCode: selectedIcon,
                                colorValue: selectedColor,
                              );
                        } else {
                          ref
                              .read(savingsGoalsProvider.notifier)
                              .updateGoal(
                                goal.copyWith(
                                  name: name,
                                  targetAmount: target,
                                  savedAmount: saved,
                                  targetDate: selectedDate,
                                  clearTargetDate: selectedDate == null,
                                  iconCode: selectedIcon,
                                  colorValue: selectedColor,
                                ),
                              );
                        }
                        Navigator.of(context).pop();
                        context.showToast(
                          message: goal == null
                              ? context.tr('goal_added_success')
                              : context.tr('goal_updated_success'),
                        );
                      },
                      child: Text(
                        goal == null ? 'Create Goal' : 'Update Goal',
                        style: const TextStyle(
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
      nameController.dispose();
      targetController.dispose();
      savedController.dispose();
    });
  }

  void _showContributionSheet(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) {
    final amountController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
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
                goal.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Add Savings',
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
              const SizedBox(height: 24),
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
                onPressed: () {
                  final amount = CurrencyInputFormatter.parse(
                    amountController.text,
                  );
                  if (amount <= 0) return;
                  ref
                      .read(savingsGoalsProvider.notifier)
                      .addContribution(goal.id, amount);
                  Navigator.of(context).pop();
                  context.showToast(message: context.tr('contribution_added_success'));
                },
                child: const Text(
                  'Save Contribution',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(amountController.dispose);
  }

  void _showDeleteGoalConfirmation(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Savings Goal'),
        content: Text('Delete "${goal.name}" from your savings goals?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(savingsGoalsProvider.notifier).deleteGoal(goal.id);
              Navigator.of(context).pop();
              context.showToast(
                message: context.tr('goal_deleted_success'),
                type: ToastType.error,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  InputDecoration _sheetInputDecoration(
    BuildContext context, {
    required String hint,
    String? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.appHintTextColor),
      filled: true,
      fillColor: context.appControlColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      prefixIcon: prefix == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 18, right: 8),
              child: Text(
                prefix,
                style: TextStyle(
                  color: context.appMutedTextColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  Widget _buildGoalIconOption(
    BuildContext context, {
    required String iconCode,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.12)
              : context.appControlColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? color : context.appBorderColor,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Icon(
          _goalIcon(iconCode),
          color: isSelected ? color : context.appMutedTextColor,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildGoalColorOption(
    BuildContext context, {
    required int colorValue,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = Color(colorValue);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? context.appPrimaryTextColor
                : context.appSurfaceColor,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isSelected
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
            : null,
      ),
    );
  }

  IconData _goalIcon(String? iconCode) {
    return _goalIconOptions[iconCode] ?? Icons.savings_rounded;
  }

  Color _goalColor(int? colorValue) {
    return Color(colorValue ?? 0xFF1E88E5);
  }

  void _showAddWalletDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String selectedSymbol = 'Rp';
        String selectedCode = 'IDR';

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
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
              const SizedBox(height: 32),
              Text(
                'New Wallet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.appPrimaryTextColor,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: balanceController,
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
                    padding: const EdgeInsets.only(right: 12, bottom: 4, left: 16),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedSymbol,
                        icon: const SizedBox.shrink(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: context.appHintTextColor,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Rp', child: Text('Rp')),
                          DropdownMenuItem(value: '\$', child: Text('\$')),
                          DropdownMenuItem(value: 'S\$', child: Text('S\$')),
                          DropdownMenuItem(value: '€', child: Text('€')),
                          DropdownMenuItem(value: '£', child: Text('£')),
                          DropdownMenuItem(value: '¥', child: Text('¥')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setModalState(() {
                              selectedSymbol = v;
                              if (v == 'Rp') {
                                selectedCode = 'IDR';
                              } else if (v == '\$') {
                                selectedCode = 'USD';
                              } else if (v == 'S\$') {
                                selectedCode = 'SGD';
                              } else if (v == '€') {
                                selectedCode = 'EUR';
                              } else if (v == '£') {
                                selectedCode = 'GBP';
                              } else if (v == '¥') {
                                selectedCode = 'JPY';
                              }
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Wallet Name (e.g. BCA, GoPay)',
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
                onPressed: () {
                  if (nameController.text.isEmpty) return;
                  final balance = CurrencyInputFormatter.parse(
                    balanceController.text,
                  );
                  ref
                      .read(walletsProvider.notifier)
                      .addWallet(
                        nameController.text, 
                        balance,
                        currencySymbol: selectedSymbol,
                        currencyCode: selectedCode,
                      );
                  Navigator.pop(context);
                  context.showToast(message: context.tr('wallet_added_success'));
                },
                child: const Text(
                  'Create Wallet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
          },
        );
      },
    );
  }

  void _showEditWalletDialog(
    BuildContext context,
    WidgetRef ref,
    Wallet wallet,
  ) {
    final nameController = TextEditingController(text: wallet.name);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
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
              const SizedBox(height: 32),
              Text(
                'Edit Wallet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.appPrimaryTextColor,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                style: TextStyle(
                  color: context.appPrimaryTextColor,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Wallet Name',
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
                onPressed: () {
                  if (nameController.text.isEmpty) return;
                  ref
                      .read(walletsProvider.notifier)
                      .updateWalletName(wallet.id, nameController.text);
                  Navigator.pop(context);
                  context.showToast(message: context.tr('wallet_updated_success'));
                },
                child: const Text(
                  'Update Wallet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    Wallet wallet,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Wallet'),
        content: Text('Are you sure you want to delete "${wallet.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(walletsProvider.notifier).deleteWallet(wallet.id);
              Navigator.pop(context);
              context.showToast(
                message: context.tr('wallet_deleted_success'),
                type: ToastType.error,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
