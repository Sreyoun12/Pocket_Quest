import '../model/account.dart';
import '../model/category.dart';
import '../model/transaction.dart';
import '../model/saving_goal.dart';
import 'transaction_service.dart';

class SavingGoalService {
  final TransactionService transactionService;
  List<SavingGoal> goals = [];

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
    if (!goal.balance.isFinite ||
        goal.balance < 0 ||
        goal.balance > goal.targetAmount) {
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
    if (goal.id == null) {
      throw Exception('Goal does not exist!');
    }

    SavingGoal? oldGoal = getSavingGoalOrNull(goalId: goal.id);

    if (oldGoal == null) {
      throw Exception('Goal does not exist!');
    }

    if (goal.name.trim().isEmpty) {
      throw Exception('Goal name must not be empty!');
    }

    if (!goal.targetAmount.isFinite || goal.targetAmount <= 0) {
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

    if (!goal.balance.isFinite || goal.balance < 0) {
      throw Exception('Goal has an invalid balance!');
    }

    if (goal.balance > 0) {
      final contributions = transactionService.transactions
          .where(
            (transaction) =>
                transaction.transactionType == TransactionType.transfer &&
                identical(transaction.destination, goal),
          )
          .toList();

      final contributedAmount = contributions.fold<double>(
        0,
        (total, transaction) => total + transaction.amount,
      );

      if (contributions.isEmpty || contributedAmount != goal.balance) {
        throw Exception(
          'Cannot refund this goal because its funding history does not match its balance!',
        );
      }

      for (final contribution in contributions) {
        if (!contribution.amount.isFinite ||
            contribution.amount <= 0 ||
            contribution.category.name.trim().isEmpty ||
            identical(contribution.source, goal)) {
          throw Exception(
            'Cannot refund this goal because its funding history is invalid!',
          );
        }
      }

      for (final contribution in contributions) {
        transactionService.addTransaction(
          transaction: Transaction(
            name: 'Refund: ${contribution.name}',
            amount: contribution.amount,
            transactionType: TransactionType.transfer,
            category: contribution.category,
            source: goal,
            destination: contribution.source,
          ),
        );
      }

      if (goal.balance.abs() <= 0.0000001) {
        goal.balance = 0;
      }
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

  // Transfer money into saving goal
  void addMoney({
    required int goalId,
    required double amount,
    required Account source,
  }) {
    SavingGoal? goal = getSavingGoalOrNull(goalId: goalId);

    if (goal == null) {
      throw Exception('Goal does not exist!');
    }

    if (!amount.isFinite || amount <= 0) {
      throw Exception('Deposit amount must be greater than 0!');
    }

    if (getGoalStatus(goalId: goalId) == GoalStatus.complete) {
      throw Exception('Goal is already completed!');
    }

    if (amount > goal.targetAmount - goal.balance) {
      throw Exception('Amount is greater than the remaining target!');
    }

    if (source.currency != goal.currency) {
      throw Exception('Source and saving goal currencies must match!');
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
