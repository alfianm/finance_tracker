import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/debt_provider.dart';
import '../../domain/debt.dart';
import '../../../wallets/presentation/providers/wallet_provider.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/l10n/locale_provider.dart';

class DebtTrackerScreen extends ConsumerWidget {
  const DebtTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtsState = ref.watch(debtsProvider);

    return Scaffold(
      backgroundColor: context.appBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Debt & Loan Tracker',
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
      body: debtsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.handshake_outlined, size: 64, color: context.appBorderColor),
                  const SizedBox(height: 16),
                  Text(
                    'No debts or loans tracked',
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
              final debt = list[index];
              return _buildDebtItem(context, ref, debt);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDebtSheet(context),
        backgroundColor: context.appActionColor,
        label: const Text('Add New'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDebtItem(BuildContext context, WidgetRef ref, Debt debt) {
    final isLoan = debt.type == DebtType.loan;
    final color = isLoan ? Colors.green : Colors.redAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: debt.isPaid ? Colors.green.withValues(alpha: 0.3) : context.appBorderColor,
        ),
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
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isLoan ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debt.personName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.appPrimaryTextColor,
                      ),
                    ),
                    Text(
                      isLoan ? 'You lent money' : 'You borrowed money',
                      style: TextStyle(fontSize: 12, color: context.appMutedTextColor),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.formatRupiah(debt.amount),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  if (debt.isPaid)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'PAID',
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (!debt.isPaid) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (debt.dueDate != null)
                  Text(
                    'Due: ${DateFormat('dd MMM yyyy').format(debt.dueDate!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.orange),
                  )
                else
                  const SizedBox(),
                TextButton.icon(
                  onPressed: () => _showPayDebtDialog(context, ref, debt),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Mark as Paid'),
                  style: TextButton.styleFrom(foregroundColor: Colors.green),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showPayDebtDialog(BuildContext context, WidgetRef ref, Debt debt) {
    final wallets = ref.watch(walletsProvider).value ?? [];
    String? selectedWalletId = wallets.isNotEmpty ? wallets.first.id : null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select wallet for this ${debt.type == DebtType.debt ? 'payment' : 'receipt'}:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedWalletId,
              items: wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
              onChanged: (v) => selectedWalletId = v,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (selectedWalletId != null) {
                ref.read(debtsProvider.notifier).markAsPaid(debt.id, selectedWalletId!);
                Navigator.pop(context);
                context.showToast(
                  message: context.tr('debt_paid_success'),
                );
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showAddDebtSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddDebtSheet(),
    );
  }
}

class _AddDebtSheet extends ConsumerStatefulWidget {
  const _AddDebtSheet();

  @override
  ConsumerState<_AddDebtSheet> createState() => _AddDebtSheetState();
}

class _AddDebtSheetState extends ConsumerState<_AddDebtSheet> {
  final _amountController = TextEditingController();
  final _personController = TextEditingController();
  final _notesController = TextEditingController();
  DebtType _selectedType = DebtType.loan;
  String? _selectedWalletId;
  DateTime? _selectedDate;
  bool _affectBalance = true;

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(walletsProvider).value ?? [];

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
            Text('Add Debt/Loan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.appPrimaryTextColor)),
            const SizedBox(height: 24),
            SegmentedButton<DebtType>(
              segments: const [
                ButtonSegment(value: DebtType.loan, label: Text('Lent Money'), icon: Icon(Icons.upload_rounded)),
                ButtonSegment(value: DebtType.debt, label: Text('Borrowed'), icon: Icon(Icons.download_rounded)),
              ],
              selected: {_selectedType},
              onSelectionChanged: (set) => setState(() => _selectedType = set.first),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0', border: InputBorder.none),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _personController,
              decoration: InputDecoration(
                hintText: 'Person Name',
                filled: true, fillColor: context.appControlColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Affect Wallet Balance'),
              subtitle: const Text('Record this as a transaction immediately'),
              value: _affectBalance,
              onChanged: (v) => setState(() => _affectBalance = v),
            ),
            if (_affectBalance) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedWalletId,
                items: wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                onChanged: (v) => setState(() => _selectedWalletId = v),
                decoration: InputDecoration(
                  labelText: 'Select Wallet',
                  filled: true, fillColor: context.appControlColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              title: Text(_selectedDate == null ? 'Set Due Date (Optional)' : DateFormat('dd MMM yyyy').format(_selectedDate!)),
              leading: const Icon(Icons.calendar_today_rounded),
              onTap: () async {
                final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)));
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  if (amount > 0 && _personController.text.isNotEmpty) {
                    await ref.read(debtsProvider.notifier).addDebt(
                      personName: _personController.text,
                      amount: amount,
                      type: _selectedType,
                      dueDate: _selectedDate,
                      notes: _notesController.text,
                      walletId: _affectBalance ? _selectedWalletId : null,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    context.showToast(
                      message: context.tr('debt_added_success'),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: context.appActionColor, foregroundColor: context.appOnActionColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text('Save Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
