import '../model/saving_goal.dart';

class SavingGoalService {
  List<SavingGoal> goals = [];

  // Add saving goal
  void addSavingGoal({required SavingGoal goal}) {
    // Check duplicate ID
    if (goal.id != null && getSavingGoalOrNull(goalId: goal.id) != null) {
      throw Exception('This goal already exists!');
    }

    // Check name
    if (goal.name.trim().isEmpty) {
      throw Exception('Goal name must not be empty!');
    }

    // Check target amount
    if (goal.targetAmount <= 0) {
      throw Exception('Target amount must be greater than 0!');
    }

    // Check current balance
    if (goal.balance < 0 || goal.balance > goal.targetAmount) {
      throw Exception('Current amount cannot be less than 0 or greater than target amount!');
    }

    // Check dates
    if (!goal.endDate.isAfter(goal.startDate)) {
      throw Exception('End date must be after start date!');
    }

    goals.add(goal);
  }

  // Update saving goal
  void updateSavingGoal({required SavingGoal goal}) {
    SavingGoal? oldGoal = getSavingGoalOrNull(goalId: goal.id);

    if (oldGoal == null) {
      throw Exception('Goal does not exist!');
    }

    if (goal.name.trim().isEmpty) {
      throw Exception('Goal name must not be empty!');
    }

    if (goal.targetAmount <= 0) {
      throw Exception('Target amount must be greater than 0!');
    }

    if (getGoalStatus(goalId: goal.id!) == GoalStatus.complete) {
      throw Exception('Completed goal cannot be updated!');
    }

    if (!goal.endDate.isAfter(goal.startDate)) {
      throw Exception('End date must be after start date!');
    }

    if (goal.targetAmount < oldGoal.balance) {
      throw Exception('Target amount cannot be less than current balance!');
    }

    oldGoal.name = goal.name.trim();
    oldGoal.targetAmount = goal.targetAmount;
    oldGoal.startDate = goal.startDate;
    oldGoal.endDate = goal.endDate;
  }

  // Remove saving goal
  void removeSavingGoal({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    goals.remove(goal);
  }

  // View all saving goals
  List<SavingGoal> viewAllSavingGoal() {
    return List.unmodifiable(goals);
  }

  // Get current balance
  double getCurrentBalance({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    return goal.balance;
  }

  // Get goal status
  GoalStatus getGoalStatus({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    if (goal.balance >= goal.targetAmount) {
      return GoalStatus.complete;
    }

    if (DateTime.now().isAfter(goal.endDate)) {
      return GoalStatus.overdue;
    }

    return GoalStatus.progress;
  }

  // Get goal period
  Duration getGoalPeriod({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    if (!goal.endDate.isAfter(goal.startDate)) {
      throw Exception('Invalid goal dates!');
    }

    return goal.endDate.difference(goal.startDate);
  }

  // Deposit money into saving goal
  void deposit({required int goalId, required double amount}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    if (amount <= 0) {
      throw Exception('Deposit amount must be greater than 0!');
    }

    if (getGoalStatus(goalId: goalId) == GoalStatus.complete) {
      throw Exception('Goal is already completed!');
    }

    if (amount > goal.targetAmount - goal.balance) {
      throw Exception('Amount is greater than the remaining target!');
    }

    goal.balance += amount;
  }

  // Withdraw money from saving goal
  void withdraw({required int goalId, required double amount}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    if (amount <= 0) {
      throw Exception('Amount must be greater than 0!');
    }

    if (goal.balance < amount) {
      throw Exception('Not enough balance to withdraw!');
    }

    goal.balance -= amount;
  }

  // Helper: Find saving goal
  SavingGoal? getSavingGoalOrNull({required int? goalId}) {
    for (SavingGoal goal in goals) {
      if (goal.id == goalId) {
        return goal;
      }
    }

    return null;
  }
}
