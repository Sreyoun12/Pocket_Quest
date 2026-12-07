import '../model/transaction.dart';

class TransactionService {
  final List<Transaction> transactions = [];

  // Add transaction
  void addTransaction({required Transaction transaction}) {
    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }

    if (transaction.category != null &&
        transaction.category!.name.trim().isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    if (transaction.id != null &&
        findTransactionOrNull(transactionId: transaction.id!) != null) {
      throw Exception('Transaction already exists!');
    }

    // Check transfer
    if (transaction.transactionType == TransactionType.transfer) {
      if (transaction.savingGoalDestination == null) {
        throw Exception('Please select a destination!');
      }

      if (identical(transaction.sourceWallet, transaction.destinationWallet)) {
        throw Exception('Wallets cannot be the same!');
      }

      if (transaction.sourceWallet.currency !=
          transaction.destinationWallet!.currency) {
        throw Exception('Currencies must be the same!');
      }
    }

    // Update balance
    if (transaction.transactionType == TransactionType.income) {
      transaction.sourceWallet.deposit(transaction.amount);
    } else if (transaction.transactionType == TransactionType.expense) {
      transaction.sourceWallet.withdraw(transaction.amount);
    } else if (transaction.transactionType == TransactionType.transfer &&
        transaction.destinationWallet != null) {
      transaction.sourceWallet.withdraw(transaction.amount);
      transaction.destinationWallet!.deposit(transaction.amount);
    } else {
      transaction.sourceWallet.withdraw(transaction.amount);
      transaction.savingGoalDestination!.currentBalance += transaction.amount;
    }
    transactions.add(transaction);
  }

  // Update transaction
  void updateTransaction({required Transaction transaction}) {
    //check if id is null
    if (transaction.id == null) {
      throw Exception('Transaction not found!');
    }
    Transaction? oldTransaction = findTransactionOrNull(
      transactionId: transaction.id!,
    );

    if (oldTransaction == null) {
      throw Exception('Transaction not found!');
    }

    if (transaction.name.trim().isEmpty ||
        transaction.category != null &&
            transaction.category!.name.trim().isEmpty) {
      throw Exception('Name and category cannot be empty!');
    }

    if (transaction.amount != oldTransaction.amount ||
        transaction.transactionType != oldTransaction.transactionType ||
        !identical(transaction.sourceWallet, oldTransaction.sourceWallet) ||
        !identical(
          transaction.destinationWallet,
          oldTransaction.destinationWallet,
        )) {
      throw Exception('Cannot change transaction details!');
    }

    oldTransaction.name = transaction.name.trim();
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

  // Get total income
  double getTotalIncome() {
    double total = 0;

    for (Transaction t in transactions) {
      if (t.transactionType == TransactionType.income) {
        total += t.amount;
      }
    }

    return total;
  }

  // Get total expense
  double getTotalExpense() {
    double total = 0;

    for (Transaction t in transactions) {
      if (t.transactionType == TransactionType.expense) {
        total += t.amount;
      }
    }

    return total;
  }

  // View expenses by category
  List<Transaction> viewTransactionsByCategory({required String categoryName}) {
    return _viewByCategory(categoryName, TransactionType.expense);
  }

  // View income by category
  List<Transaction> viewIncomeByCategory({required String categoryName}) {
    return _viewByCategory(categoryName, TransactionType.income);
  }

  // View transfers by category
  List<Transaction> viewTransfersByCategory({required String categoryName}) {
    return _viewByCategory(categoryName, TransactionType.transfer);
  }

  // Find transactions by category
  List<Transaction> _viewByCategory(String categoryName, TransactionType type) {
    String name = categoryName.trim().toLowerCase();

    if (name.isEmpty) {
      throw Exception('Category name cannot be empty!');
    }

    return transactions.where((t) {
      return t.transactionType == type &&
          t.category != null &&
          t.category!.name.trim().toLowerCase() == name;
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
}
