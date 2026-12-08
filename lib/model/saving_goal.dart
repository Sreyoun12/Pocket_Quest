import 'account.dart';

enum GoalStatus { complete, overdue, progress }

class SavingGoal {
  int? id;
  String name;
  double currentBalance;
  double targetAmount;

  GoalStatus status;
  DateTime startDate;
  DateTime endDate;

  SavingGoal({
    this.id,
    required this.name,
    this.currentBalance = 0,
    required this.targetAmount,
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
}
