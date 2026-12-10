enum GoalStatus { completed, notCompleted }

class SavingGoal {
  int? id;
  String name;
  double currentBalance;
  double targetAmount;

  GoalStatus status;

  SavingGoal({
    this.id,
    required this.name,
    this.currentBalance = 0,
    required this.targetAmount,
    this.status = GoalStatus.notCompleted,
  });

  double get remainingAmount => targetAmount - currentBalance;
  double get savingGoalPercentage => (currentBalance / targetAmount) * 100;
}
