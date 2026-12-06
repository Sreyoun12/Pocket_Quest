import '../model/transaction.dart';

class TransactionService {
  List<Transaction> transactions = [];

  // Add transaction
  void addTransaction({required Transaction transaction}) {
    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }

    if (transaction.category.name.trim().isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    // Check duplicate ID
    if (transaction.id != null &&
        findTransactionOrNull(transactionId: transaction.id!) != null) {
      throw Exception('Transaction already exists!');
    }

    // Check amount
    if (!transaction.amount.isFinite || transaction.amount <= 0) {
      throw Exception('Amount must be greater than 0!');
    }

    // Transfer must have destination
    if (transaction.transactionType == TransactionType.transfer &&
        transaction.destination == null) {
      throw Exception('Destination is required for transfer!');
    }

    // Source and destination must be different
    if (transaction.transactionType == TransactionType.transfer &&
        identical(transaction.source, transaction.destination)) {
      throw Exception('Source and destination cannot be the same!');
    }

    // Check source balance
    if (transaction.transactionType != TransactionType.income &&
        transaction.source.balance < transaction.amount) {
      throw Exception('Balance is insufficient!');
    }

    // Update account balances
    transaction.name = transaction.name.trim();
    if (transaction.transactionType == TransactionType.income) {
      transaction.source.deposit(transaction.amount);
    } else if (transaction.transactionType == TransactionType.expense) {
      transaction.source.withdraw(transaction.amount);
    } else if (transaction.transactionType == TransactionType.transfer) {
      transaction.source.withdraw(transaction.amount);
      transaction.destination!.deposit(transaction.amount);
    }

    transactions.add(transaction);
  }

  // Update transaction
  void updateTransaction({required Transaction transaction}) {
    if (transaction.id == null) {
      throw Exception('Transaction does not exist!');
    }

    Transaction? transactionOrnull = findTransactionOrNull(
      transactionId: transaction.id!,
    );
    if (transactionOrnull == null) {
      throw Exception('Transaction does not exist!');
    }

    if (transaction.category.name.trim().isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }

    if (transaction.createdAt.isAfter(DateTime.now())) {
      throw Exception('Transaction date cannot be in the future!');
    }

    // Do not allow changing important transaction information
    if (transaction.amount != transactionOrnull.amount) {
      throw Exception('Amount cannot be changed!');
    }

    if (transaction.transactionType != transactionOrnull.transactionType) {
      throw Exception('Transaction type cannot be changed!');
    }

    if (!identical(transaction.destination, transactionOrnull.destination)) {
      throw Exception('Destination cannot be changed!');
    }

    if (!identical(transaction.source, transactionOrnull.source)) {
      throw Exception('Source cannot be changed!');
    }

    // Update transaction information
    transactionOrnull.name = transaction.name.trim();
    transactionOrnull.category = transaction.category;
    transactionOrnull.updatedAt = DateTime.now();
  }

  // View all transactions
  List<Transaction> viewAllTransactions() {
    return List.unmodifiable(transactions);
  }

  // View transactions by type
  List<Transaction> viewTransactionsByType({
    required TransactionType transactionType,
  }) {
    return transactions.where((transaction) {
      return transaction.transactionType == transactionType;
    }).toList();
  }

  // Get total income
  double getTotalIncome() {
    double total = 0;

    for (Transaction transaction in transactions) {
      if (transaction.transactionType == TransactionType.income) {
        total += transaction.amount;
      }
    }

    return total;
  }

  // Get total expense
  double getTotalExpense() {
    double total = 0;

    for (Transaction transaction in transactions) {
      if (transaction.transactionType == TransactionType.expense) {
        total += transaction.amount;
      }
    }

    return total;
  }

  // View all expenses by category
  List<Transaction> viewTransactionsByCategory({required String categoryName}) {
    String key = categoryName.trim().toLowerCase();

    if (key.isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    return transactions.where((transaction) {
      return transaction.transactionType == TransactionType.expense &&
          transaction.category.name.trim().toLowerCase() == key;
    }).toList();
  }

  //view all income by category
  List<Transaction> viewIncomeByCategory({required String categoryName}) {
    String key = categoryName.trim().toLowerCase();

    if (key.isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    return transactions.where((transaction) {
      return transaction.transactionType == TransactionType.income &&
          transaction.category.name.trim().toLowerCase() == key;
    }).toList();
  }

  // View all transfers by category
  List<Transaction> viewTransfersByCategory({required String categoryName}) {
    String key = categoryName.trim().toLowerCase();

    if (key.isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    return transactions.where((transaction) {
      return transaction.transactionType == TransactionType.transfer &&
          transaction.category.name.trim().toLowerCase() == key;
    }).toList();
  }

  // Helper: Find transaction
  Transaction? findTransactionOrNull({required int transactionId}) {
    for (Transaction transaction in transactions) {
      if (transaction.id == transactionId) {
        return transaction;
      }
    }

    return null;
  }
}
