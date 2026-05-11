import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/savings_goal_repository.dart';
import '../../domain/savings_goal.dart';

final savingsGoalsProvider =
    AsyncNotifierProvider<SavingsGoalsNotifier, List<SavingsGoal>>(() {
      return SavingsGoalsNotifier();
    });

class SavingsGoalsNotifier extends AsyncNotifier<List<SavingsGoal>> {
  @override
  Future<List<SavingsGoal>> build() async {
    return _loadGoals();
  }

  Future<List<SavingsGoal>> _loadGoals() async {
    final repository = ref.read(savingsGoalRepositoryProvider);
    return repository.getGoals();
  }

  Future<void> addGoal({
    required String name,
    required double targetAmount,
    double savedAmount = 0,
    DateTime? targetDate,
    String? iconCode,
    int? colorValue,
  }) async {
    final repository = ref.read(savingsGoalRepositoryProvider);
    final goal = SavingsGoal(
      id: const Uuid().v4(),
      name: name.trim(),
      targetAmount: targetAmount,
      savedAmount: _normalizeSavedAmount(savedAmount, targetAmount),
      targetDate: targetDate,
      iconCode: iconCode,
      colorValue: colorValue,
    );
    await repository.insertGoal(goal);
    state = await AsyncValue.guard(_loadGoals);
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    final repository = ref.read(savingsGoalRepositoryProvider);
    await repository.updateGoal(
      goal.copyWith(
        name: goal.name.trim(),
        savedAmount: _normalizeSavedAmount(goal.savedAmount, goal.targetAmount),
      ),
    );
    state = await AsyncValue.guard(_loadGoals);
  }

  Future<void> addContribution(String id, double amount) async {
    final currentState = state.value;
    if (currentState == null) return;

    final index = currentState.indexWhere((goal) => goal.id == id);
    if (index == -1) return;

    final goal = currentState[index];
    final updatedGoal = goal.copyWith(
      savedAmount: _normalizeSavedAmount(
        goal.savedAmount + amount,
        goal.targetAmount,
      ),
    );
    final repository = ref.read(savingsGoalRepositoryProvider);
    await repository.updateGoal(updatedGoal);
    state = await AsyncValue.guard(_loadGoals);
  }

  Future<void> deleteGoal(String id) async {
    final repository = ref.read(savingsGoalRepositoryProvider);
    await repository.deleteGoal(id);
    state = await AsyncValue.guard(_loadGoals);
  }

  double _normalizeSavedAmount(double savedAmount, double targetAmount) {
    if (savedAmount < 0) return 0;
    if (targetAmount <= 0) return savedAmount;
    return savedAmount > targetAmount ? targetAmount : savedAmount;
  }
}
