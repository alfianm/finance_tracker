import 'package:finance_tracker/features/transactions/domain/category.dart';

class BudgetStatus {
  final Category category;
  final double spent;
  
  BudgetStatus({required this.category, required this.spent});

  double get limit => category.budgetLimit ?? 0;
  double get remaining => limit - spent;
  double get percentage => limit > 0 ? (spent / limit) : 0;
  bool get isExceeded => spent > limit;
}
