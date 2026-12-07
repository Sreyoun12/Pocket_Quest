import '../model/transaction.dart';

class TransactionService {
  final List<Transaction> transactions = [];

  // Add transaction
  void addTransaction({required Transaction transaction}) {
    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }

    if (transaction.category.name.trim().isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    if (transaction.id != null &&
        findTransactionOrNull(transactionId: transaction.id!) != null) {
      throw Exception('Transaction already exists!');
    }

    // Check transfer
    if (transaction.transactionType == TransactionType.transfer) {
      if (transaction.destination == null) {
        throw Exception('Please select a destination!');
      }

      if (identical(transaction.source, transaction.destination)) {
        throw Exception('Accounts cannot be the same!');
      }

      if (transaction.source.currency !=
          transaction.destination!.currency) {
        throw Exception('Currencies must be the same!');
      }
    }

    // Update balance
    if (transaction.transactionType == TransactionType.income) {
      transaction.source.deposit(transaction.amount);
    } else if (transaction.transactionType == TransactionType.expense) {
      transaction.source.withdraw(transaction.amount);
    } else {
      transaction.source.withdraw(transaction.amount);
      transaction.destination!.deposit(transaction.amount);
    }
    transactions.add(transaction);
  }

  // Update transaction
  void updateTransaction({required Transaction transaction}) {
    Transaction? oldTransaction = findTransactionOrNull(
      transactionId: transaction.id ?? -1,
    );

    if (oldTransaction == null) {
      throw Exception('Transaction not found!');
    }

    if (transaction.name.trim().isEmpty ||
        transaction.category.name.trim().isEmpty) {
      throw Exception('Name and category cannot be empty!');
    }

    if (transaction.amount != oldTransaction.amount ||
        transaction.transactionType != oldTransaction.transactionType ||
        !identical(transaction.source, oldTransaction.source) ||
        !identical(transaction.destination, oldTransaction.destination)) {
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
  List<Transaction> viewTransactionsByCategory({
    required String categoryName,
  }) {
    return _viewByCategory(categoryName, TransactionType.expense);
  }

  // View income by category
  List<Transaction> viewIncomeByCategory({
    required String categoryName,
  }) {
    return _viewByCategory(categoryName, TransactionType.income);
  }

  // View transfers by category
  List<Transaction> viewTransfersByCategory({
    required String categoryName,
  }) {
    return _viewByCategory(categoryName, TransactionType.transfer);
  }

  // Find transactions by category
  List<Transaction> _viewByCategory(
    String categoryName,
    TransactionType type,
  ) {
    String name = categoryName.trim().toLowerCase();

    if (name.isEmpty) {
      throw Exception('Category name cannot be empty!');
    }

    return transactions.where((t) {
      return t.transactionType == type &&
          t.category.name.trim().toLowerCase() == name;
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
