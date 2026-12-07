import 'account.dart';

enum GoalStatus { complete, overdue, progress }

class SavingGoal {
  int? id;
  String name;
  double currentBalance;
  double targetAmount;
  String currency;

  GoalStatus status;
  DateTime startDate;
  DateTime endDate;

  SavingGoal({
    this.id,
    required this.name,
    this.currentBalance = 0,
    required this.targetAmount,
    this.currency = 'USD',
    required this.startDate,
    required this.endDate,
    this.status = GoalStatus.progress,
  });

  double get remainingAmount => targetAmount - currentBalance;
  double get savingGoalPercentage => (currentBalance / targetAmount) * 100;
  // Get goal status
  GoalStatus getGoalStatus() {
    if (currentBalance == targetAmount && !DateTime.now().isAfter(endDate)) {
      return GoalStatus.complete;
    }

    if (currentBalance < targetAmount && DateTime.now().isAfter(endDate)) {
      return GoalStatus.overdue;
    }

    return GoalStatus.progress;
  }

  // Get currency symbol
  String get currencySymbol {
    if (currency == 'USD') return '\$';
    if (currency == 'KHR') return '៛';
    return currency;
  }

  // Get formatted balance
  String get formattedBalance {
    return currency == 'USD'
        ? '\$${currentBalance.toStringAsFixed(2)}'
        : '${currentBalance.toStringAsFixed(2)}$currencySymbol';
  }

  num getRemainingTargetAmount() {}
}
