import '../model/account.dart';
import '../model/transaction.dart';
import '../model/saving_goal.dart';
import 'transaction_service.dart';

class SavingGoalService {
  final TransactionService transactionService;
  final List<SavingGoal> goals = [];

  SavingGoalService({required this.transactionService});

  // Create saving goal
  void createSavingGoal({required SavingGoal goal}) {
    // Check duplicate ID
    if (goal.id != null && getSavingGoalOrNull(goalId: goal.id) != null) {
      throw Exception('This goal already exists!');
    }

    // Check name
    if (goal.name.trim().isEmpty) {
      throw Exception('Goal name must not be empty!');
    }

    // Check target amount
    if (!goal.targetAmount.isFinite || goal.targetAmount <= 0) {
      throw Exception('Target amount must be greater than 0!');
    }

    // Check current balance
    if (!goal.currentBalance.isFinite ||
        goal.currentBalance < 0 ||
        goal.currentBalance > goal.targetAmount) {
      throw Exception(
        'Current amount cannot be less than 0 or greater than target amount!',
      );
    }

    // Check dates
    if (!goal.endDate.isAfter(goal.startDate)) {
      throw Exception('End date must be after start date!');
    }

    goals.add(goal);
  }

  // Update saving goal
  void updateSavingGoal({required SavingGoal goal}) {
    // Check ID
    if (goal.id == null) {
      throw Exception('Goal does not exist!');
    }

    SavingGoal? oldGoal = getSavingGoalOrNull(goalId: goal.id);

    if (oldGoal == null) {
      throw Exception('Goal does not exist!');
    }

    // Check completed goal
    if (oldGoal.getGoalStatus() == GoalStatus.complete) {
      throw Exception('Completed goal cannot be updated!');
    }

    // Check name
    if (goal.name.trim().isEmpty) {
      throw Exception('Goal name must not be empty!');
    }

    // Check target amount
    if (!goal.targetAmount.isFinite || goal.targetAmount <= 0) {
      throw Exception('Target amount must be greater than 0!');
    }

    // Check current balance
    if (!oldGoal.currentBalance.isFinite ||
        oldGoal.currentBalance < 0 ||
        goal.targetAmount < oldGoal.currentBalance) {
      throw Exception('Target amount cannot be less than current balance!');
    }

    // Check dates
    if (!goal.endDate.isAfter(goal.startDate)) {
      throw Exception('End date must be after start date!');
    }

    // Update goal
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

    if (goal.getGoalStatus() == GoalStatus.complete) {
      throw Exception('Completed goal cannot be deleted!');
    }

    goals.remove(goal);
    // Remove all transactions related to this goal
    transactionService.removeTransactionsByGoal(goalId: goalId);
  }

  // View all goals
  List<SavingGoal> viewAllSavingGoal() {
    return List.unmodifiable(goals);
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

    if (goal.getGoalStatus() == GoalStatus.complete) {
      throw Exception('Goal is already completed!');
    }

    if (amount > goal.remainingAmount) {
      throw Exception('Amount exceeds remaining target!');
    }

    transactionService.addTransaction(
      transaction: Transaction(
        name: 'Add money to ${goal.name}',
        amount: amount,
        transactionType: TransactionType.transfer,
        sourceWallet: source,
        savingGoalDestination: goal,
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
