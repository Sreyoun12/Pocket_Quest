import '../model/transaction.dart';

class TransactionService {
  List<Transaction> transactions = [];

  // Add transaction
  void addTransaction({required Transaction transaction}) {
    // Check duplicate ID
    if (transaction.id != null &&
        findTransactionOrNull(transactionId: transaction.id!) != null) {
      throw Exception('Transaction already exists!');
    }

    // Check amount
    if (transaction.amount <= 0) {
      throw Exception('Amount must be greater than 0!');
    }

    // Income and expense must not have destination
    if (transaction.transactionType != TransactionType.transfer &&
        transaction.destination != null) {
      throw Exception('Income and expense must not have a destination!');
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

  // Remove transaction
  void removeTransaction({required int transactionId}) {
    Transaction? transaction =
        findTransactionOrNull(transactionId: transactionId);

    if (transaction == null) {
      throw Exception('Transaction does not exist!');
    }

    // Check if transaction is within 24 hours
    Duration age = DateTime.now().difference(transaction.createdAt);

    if (age.isNegative || age > const Duration(hours: 24)) {
      throw Exception('Transaction can only be removed within 24 hours!');
    }

    // Check balance before reversing income
    if (transaction.transactionType == TransactionType.income &&
        transaction.source.balance < transaction.amount) {
      throw Exception('Not enough balance to remove this income!');
    }

    // Check destination before reversing transfer
    if (transaction.transactionType == TransactionType.transfer) {
      if (transaction.destination == null) {
        throw Exception('Destination does not exist!');
      }

      if (transaction.destination!.balance < transaction.amount) {
        throw Exception('Destination balance is insufficient!');
      }
    }

    // Reverse the balance changes
    if (transaction.transactionType == TransactionType.income) {
      transaction.source.withdraw(transaction.amount);
    } else if (transaction.transactionType == TransactionType.expense) {
      transaction.source.deposit(transaction.amount);
    } else if (transaction.transactionType == TransactionType.transfer) {
      transaction.destination!.withdraw(transaction.amount);
      transaction.source.deposit(transaction.amount);
    }

    transactions.remove(transaction);
  }

  // Update transaction
  void updateTransaction({required Transaction transaction}) {
    if (transaction.id == null) {
      throw Exception('Transaction does not exist!');
    }

    Transaction? oldTransaction =
        findTransactionOrNull(transactionId: transaction.id!);

    if (oldTransaction == null) {
      throw Exception('Transaction does not exist!');
    }

    if (transaction.name.trim().isEmpty) {
      throw Exception('Transaction name cannot be empty!');
    }

    if (transaction.category.name.trim().isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    if (transaction.createdAt.isAfter(DateTime.now())) {
      throw Exception('Transaction date cannot be in the future!');
    }

    // Do not allow changing important transaction information
    if (transaction.amount != oldTransaction.amount) {
      throw Exception('Amount cannot be changed!');
    }

    if (transaction.transactionType != oldTransaction.transactionType) {
      throw Exception('Transaction type cannot be changed!');
    }

    if (!identical(transaction.destination, oldTransaction.destination)) {
      throw Exception('Destination cannot be changed!');
    }

    if (!identical(transaction.source, oldTransaction.source)) {
      throw Exception('Source cannot be changed!');
    }

    // Update transaction information
    oldTransaction.name = transaction.name.trim();
    oldTransaction.category = transaction.category;
    oldTransaction.updatedAt = DateTime.now();
  }

  // View all transactions
  List<Transaction> viewAllTransactions() {
    return List.unmodifiable(transactions);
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

  // Get expense total by category
  Map<String, double> getExpenseTotalsByCategory({
    required String categoryName,
  }) {
    String key = categoryName.trim().toLowerCase();

    if (key.isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    double total = 0;

    for (Transaction transaction in transactions) {
      if (transaction.transactionType == TransactionType.expense &&
          transaction.category.name.trim().toLowerCase() == key) {
        total += transaction.amount;
      }
    }

    return {categoryName: total};
  }

  // View expenses by category
  List<Transaction> viewExpensesByCategory({
    required String categoryName,
  }) {
    String key = categoryName.trim().toLowerCase();

    if (key.isEmpty) {
      throw Exception('Category cannot be empty!');
    }

    return transactions.where((transaction) {
      return transaction.transactionType == TransactionType.expense &&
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