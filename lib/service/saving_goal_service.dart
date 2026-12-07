import '../model/account.dart';
import '../model/category.dart';
import '../model/transaction.dart';
import '../model/saving_goal.dart';
import 'transaction_service.dart';

class SavingGoalService {
  final TransactionService transactionService;
  final List<SavingGoal> goals = [];

  SavingGoalService({required this.transactionService});

  // Create goal
  void createSavingGoal({required SavingGoal goal}) {
    if (goal.id != null && getSavingGoalOrNull(goalId: goal.id) != null) {
      throw Exception('Goal already exists!');
    }

    if (goal.name.trim().isEmpty ||
        goal.targetAmount <= 0 ||
        !goal.targetAmount.isFinite ||
        goal.balance < 0 ||
        goal.balance > goal.targetAmount ||
        !goal.balance.isFinite ||
        !goal.endDate.isAfter(goal.startDate)) {
      throw Exception('Invalid goal information!');
    }

    goals.add(goal);
  }

  // Update goal
  void updateSavingGoal({required SavingGoal goal}) {
    SavingGoal? oldGoal = getSavingGoalOrNull(goalId: goal.id);

    if (oldGoal == null) {
      throw Exception('Goal not found!');
    }

    if (getGoalStatus(goalId: goal.id!) == GoalStatus.complete) {
      throw Exception('Completed goal cannot be updated!');
    }

    if (goal.name.trim().isEmpty ||
        goal.targetAmount <= 0 ||
        !goal.targetAmount.isFinite ||
        goal.targetAmount < oldGoal.balance ||
        !goal.endDate.isAfter(goal.startDate)) {
      throw Exception('Invalid goal information!');
    }

    oldGoal.name = goal.name.trim();
    oldGoal.targetAmount = goal.targetAmount;
    oldGoal.startDate = goal.startDate;
    oldGoal.endDate = goal.endDate;
  }

  // Delete goal
  void removeSavingGoal({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    if (goal.balance > 0) {
      throw Exception('Please withdraw the saved money before deleting!');
    }

    goals.remove(goal);
  }

  // View all goals
  List<SavingGoal> viewAllSavingGoal() {
    return List.unmodifiable(goals);
  }

  // Get current balance
  double getCurrentBalance({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    return goal.balance;
  }

  // Get goal status
  GoalStatus getGoalStatus({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }
    if (goal.balance >= goal.targetAmount) {
      return GoalStatus.complete;
    }
    if (DateTime.now().isAfter(goal.endDate)) {
      return GoalStatus.overdue;
    }

    return GoalStatus.progress;
  }

  // Get goal duration
  Duration getGoalPeriod({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    return goal.endDate.difference(goal.startDate);
  }

  // Add money to goal
  void addMoney({
    required int goalId,
    required double amount,
    required Account source,
  }) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    if (!amount.isFinite || amount <= 0) {
      throw Exception('Invalid amount!');
    }

    if (getGoalStatus(goalId: goalId) == GoalStatus.complete) {
      throw Exception('Goal is already completed!');
    }

    if (amount > goal.targetAmount - goal.balance) {
      throw Exception('Amount exceeds remaining target!');
    }

    transactionService.addTransaction(
      transaction: Transaction(
        name: 'Add money to ${goal.name}',
        amount: amount,
        transactionType: TransactionType.transfer,
        category: Category(name: 'Saving Goal'),
        source: source,
        destination: goal,
      ),
    );
  }

  // Find goal
  SavingGoal? getSavingGoalOrNull({required int? goalId}) {
    for (SavingGoal goal in goals) {
      if (goal.id == goalId) {
        return goal;
      }
    }

    return null;
  }
}
