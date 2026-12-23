import 'package:pocket_quest/model/wallet.dart';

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

    // Check if goal is completed
    if (oldGoal.status == GoalStatus.completed) {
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

    // Update goal
    oldGoal.name = goal.name.trim();
    oldGoal.note = goal.note?.trim();
    oldGoal.targetAmount = goal.targetAmount;
  }

  // Delete goal
  void removeSavingGoal({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    if (goal.status == GoalStatus.completed) {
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

  // Add money to goal
  void addMoney({
    required int goalId,
    required double amount,
    required Wallet source,
  }) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    if (!amount.isFinite || amount <= 0) {
      throw Exception('Invalid amount!');
    }

    if (goal.status == GoalStatus.completed) {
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

  //Filter goals by status
  List<SavingGoal> filterGoalsByStatus({required GoalStatus status}) {
    return goals.where((goal) => goal.status == status).toList();
  }

  //set goal status to completed
  void completeGoal({required int goalId}) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal not found!');
    }

    if (goal.status == GoalStatus.completed) {
      throw Exception('Goal is already completed!');
    }

    if (goal.currentBalance < goal.targetAmount) {
      throw Exception(
        'Cannot complete goal. Current balance is less than target amount.',
      );
    }

    // Spend each contribution from the wallet that funded the goal.
    final contributions = transactionService
        .viewAllTransactions()
        .where((transaction) => transaction.savingGoalDestination == goal)
        .toList();
    final contributedAmount = contributions.fold<double>(
      0,
      (total, transaction) => total + transaction.amount,
    );
    if ((contributedAmount - goal.currentBalance).abs() > 0.000001) {
      throw Exception('Goal funds do not match their contribution records.');
    }

    for (final contribution in contributions) {
      transactionService.addGoalExpense(
        transaction: Transaction(
          name: 'Complete goal: ${goal.name}',
          amount: contribution.amount,
          transactionType: TransactionType.expense,
          sourceWallet: contribution.sourceWallet,
          savingGoalDestination: goal,
        ),
      );
    }

    goal.status = GoalStatus.completed;
  }

  //get all completed goals
  List<SavingGoal> getCompletedGoals() {
    return goals.where((goal) => goal.status == GoalStatus.completed).toList();
  }

  //get all not completed goals
  List<SavingGoal> getNotCompletedGoals() {
    return goals
        .where((goal) => goal.status == GoalStatus.notCompleted)
        .toList();
  }

  //get goal length by status
  int getGoalCountByStatus({required GoalStatus status}) {
    return goals.where((goal) => goal.status == status).length;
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
