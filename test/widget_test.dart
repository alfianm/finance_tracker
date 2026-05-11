import 'package:flutter_test/flutter_test.dart';

import 'package:finance_tracker/features/security/domain/pin_credential.dart';
import 'package:finance_tracker/features/savings/domain/savings_goal.dart';
import 'package:finance_tracker/features/transactions/domain/category.dart';

void main() {
  test('category JSON keeps style metadata', () {
    const category = Category(
      id: 'category-1',
      name: 'Makanan',
      type: CategoryType.expense,
      iconCode: 'food',
      colorValue: 0xFFFF7043,
    );

    final parsed = Category.fromJson(category.toJson());

    expect(parsed.id, category.id);
    expect(parsed.name, category.name);
    expect(parsed.type, category.type);
    expect(parsed.iconCode, category.iconCode);
    expect(parsed.colorValue, category.colorValue);
  });

  test('savings goal JSON keeps target progress data', () {
    final targetDate = DateTime(2026, 12, 31);
    final goal = SavingsGoal(
      id: 'goal-1',
      name: 'Japan Trip',
      targetAmount: 25000000,
      savedAmount: 7500000,
      targetDate: targetDate,
      iconCode: 'travel',
      colorValue: 0xFF1E88E5,
    );

    final parsed = SavingsGoal.fromJson(goal.toJson());

    expect(parsed.id, goal.id);
    expect(parsed.name, goal.name);
    expect(parsed.targetAmount, goal.targetAmount);
    expect(parsed.savedAmount, goal.savedAmount);
    expect(parsed.targetDate, targetDate);
    expect(parsed.iconCode, goal.iconCode);
    expect(parsed.colorValue, goal.colorValue);
    expect(parsed.progress, 0.3);
  });

  test('PIN credential hashes and verifies without storing plain PIN', () {
    const salt = 'fixed-test-salt';
    const pin = '1234';

    final credential = PinCredential(
      salt: salt,
      hash: PinCredential.hashPin(pin, salt),
    );

    expect(credential.hash, isNot(pin));
    expect(credential.matches(pin), isTrue);
    expect(credential.matches('4321'), isFalse);
  });
}
