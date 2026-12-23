import '../model/category.dart';
import '../model/saving_goal.dart';
import '../model/transaction.dart';

class TransactionService {
  final List<Transaction> transactions = [];

  // Add transaction
  void addTransaction({required Transaction transaction}) {
    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }

    if (!transaction.amount.isFinite || transaction.amount <= 0) {
      throw Exception('Transaction amount must be greater than 0!');
    }

    if (transaction.id != null &&
        findTransactionOrNull(transactionId: transaction.id!) != null) {
      throw Exception('Transaction already exists!');
    }

    if (transaction.transactionType == TransactionType.transfer) {
      if (transaction.destinationWallet != null &&
          transaction.savingGoalDestination != null) {
        throw Exception('Select only one transfer destination!');
      }

      if (transaction.destinationWallet == null &&
          transaction.savingGoalDestination == null) {
        throw Exception('Please select a destination!');
      }

      if (transaction.destinationWallet != null &&
          identical(transaction.sourceWallet, transaction.destinationWallet)) {
        throw Exception('Wallets cannot be the same!');
      }
    }

    //check if virtual balance is enough for transfer to saving goal
    if (transaction.transactionType == TransactionType.transfer &&
        transaction.savingGoalDestination != null &&
        transaction.amount > transaction.sourceWallet.virtualBalance) {
      throw Exception(
        'Insufficient virtual balance for transfer to saving goal.',
      );
    }

    if (transaction.transactionType == TransactionType.transfer &&
        transaction.savingGoalDestination != null) {
      final goal = transaction.savingGoalDestination!;
      if (goal.status == GoalStatus.completed) {
        throw Exception('Completed goal cannot receive money!');
      }
      if (transaction.amount > goal.remainingAmount) {
        throw Exception('Amount exceeds remaining target!');
      }
    }

    //update wallet current balance and virtual balance
    if (transaction.transactionType == TransactionType.income) {
      transaction.sourceWallet.deposit(transaction.amount);
    } else if (transaction.transactionType == TransactionType.expense) {
      transaction.sourceWallet.withdraw(transaction.amount);
    } else if (transaction.transactionType == TransactionType.transfer) {
      if (transaction.destinationWallet != null) {
        transaction.sourceWallet.withdraw(transaction.amount);
        transaction.destinationWallet!.deposit(transaction.amount);
      } else if (transaction.savingGoalDestination != null) {
        transaction.sourceWallet.withdrawFromVirtual(transaction.amount);
        transaction.savingGoalDestination!.currentBalance += transaction.amount;
      }
    }

    transactions.add(transaction);
  }

  // Record spending from money already reserved for a saving goal.
  void addGoalExpense({required Transaction transaction}) {
    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }
    if (!transaction.amount.isFinite || transaction.amount <= 0) {
      throw Exception('Transaction amount must be greater than 0!');
    }
    if (transaction.transactionType != TransactionType.expense ||
        transaction.savingGoalDestination == null) {
      throw Exception('Goal spending must be an expense for a goal.');
    }
    transaction.sourceWallet.spendReserved(transaction.amount);
    transactions.add(transaction);
  }

  // Update transaction
  void updateTransaction({required Transaction transaction}) {
    if (transaction.id == null) {
      throw Exception('Transaction not found!');
    }

    Transaction? oldTransaction = findTransactionOrNull(
      transactionId: transaction.id!,
    );

    if (oldTransaction == null) {
      throw Exception('Transaction not found!');
    }

    if (transaction.name.trim().isEmpty) {
      throw Exception('Name cannot be empty!');
    }

    if (transaction.amount != oldTransaction.amount ||
        transaction.transactionType != oldTransaction.transactionType ||
        !identical(transaction.sourceWallet, oldTransaction.sourceWallet) ||
        !identical(
          transaction.savingGoalDestination,
          oldTransaction.savingGoalDestination,
        ) ||
        !identical(
          transaction.destinationWallet,
          oldTransaction.destinationWallet,
        )) {
      throw Exception('Cannot change transaction details!');
    }

    oldTransaction.name = transaction.name.trim();
    oldTransaction.note = transaction.note?.trim();
    oldTransaction.category = transaction.category;
    oldTransaction.updatedAt = DateTime.now();
  }

  // View all transactions
  List<Transaction> viewAllTransactions() {
    return List.unmodifiable(transactions);
  }

  // View transactions by type
  List<Transaction> viewTransactionsByType({
    required TransactionType transactionType,
  }) {
    return transactions
        .where((t) => t.transactionType == transactionType)
        .toList();
  }

  // Get this month total income
  double getTotalIncome() {
    double total = 0;

    for (Transaction t in transactions) {
      if (t.transactionType == TransactionType.income) {
        total += t.amount;
      }
    }

    return total;
  }

  // Get this month total expense
  double getTotalExpense() {
    double total = 0;

    for (Transaction t in transactions) {
      if (t.transactionType == TransactionType.expense) {
        total += t.amount;
      }
    }

    return total;
  }

  //monthly income and expense
  double getMonthlyIncome(int month, int year) {
    double total = 0;

    for (Transaction t in transactions) {
      if (t.transactionType == TransactionType.income &&
          t.createdAt.month == month &&
          t.createdAt.year == year) {
        total += t.amount;
      }
    }

    return total;
  }

  double getMonthlyExpense(int month, int year) {
    double total = 0;

    for (Transaction t in transactions) {
      if (t.transactionType == TransactionType.expense &&
          t.createdAt.month == month &&
          t.createdAt.year == year) {
        total += t.amount;
      }
    }

    return total;
  }

  // View expenses by category
  List<Transaction> viewTransactionsByCategory({required Category category}) {
    return _viewByCategory(category, TransactionType.expense);
  }

  // View income by category
  List<Transaction> viewIncomeByCategory({required Category category}) {
    return _viewByCategory(category, TransactionType.income);
  }

  // View transfers by category
  List<Transaction> viewTransfersByCategory({required Category category}) {
    return _viewByCategory(category, TransactionType.transfer);
  }

  // Find transactions by category
  List<Transaction> _viewByCategory(Category category, TransactionType type) {
    return transactions.where((t) {
      return t.transactionType == type && t.category == category;
    }).toList();
  }

  // Find transaction by ID
  Transaction? findTransactionOrNull({required int transactionId}) {
    for (Transaction t in transactions) {
      if (t.id == transactionId) {
        return t;
      }
    }

    return null;
  }

  // Remove transactions by goal
  void removeTransactionsByGoal({required int goalId}) {
    final goalTransactions = transactions
        .where((transaction) => transaction.savingGoalDestination?.id == goalId)
        .toList();

    for (final transaction in goalTransactions) {
      if (transaction.transactionType == TransactionType.transfer) {
        transaction.sourceWallet.depositToVirtual(transaction.amount);
      }
    }

    transactions.removeWhere(
      (transaction) => transaction.savingGoalDestination?.id == goalId,
    );
  }
}
