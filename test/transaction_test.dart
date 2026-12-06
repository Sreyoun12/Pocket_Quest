import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/category.dart';
import 'package:pocket_quest/model/saving_goal.dart';
import 'package:pocket_quest/model/transaction.dart';
import 'package:pocket_quest/model/wallet.dart';
import 'package:pocket_quest/service/transaction_service.dart';

void main() {
  late TransactionService service;
  late Wallet wallet;
  late Category food;
  late Category salary;

  setUp(() {
    service = TransactionService();

    wallet = Wallet(name: 'My Wallet', balance: 100);

    food = Category(id: 1, name: 'Food');
    salary = Category(id: 2, name: 'Salary');
  });

  group('Add Transaction', () {
    test('should add an expense and update wallet balance', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);

      expect(service.viewAllTransactions().length, 1);
      expect(wallet.balance, 70);
    });

    test('should add income and update wallet balance', () {
      final income = Transaction(
        id: 2,
        name: 'Salary',
        amount: 50,
        transactionType: TransactionType.income,
        category: salary,
        source: wallet,
      );

      service.addTransaction(transaction: income);

      expect(wallet.balance, 150);
    });

    test('should not add a duplicate transaction ID', () {
      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: transaction);

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not add an invalid amount', () {
      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 0,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not add an expense with a destination', () {
      final savingGoal = SavingGoal(
        id: 1,
        name: 'New Phone',
        targetAmount: 500,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
        destination: savingGoal,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not add a transfer without a destination', () {
      final transaction = Transaction(
        id: 1,
        name: 'Transfer',
        amount: 20,
        transactionType: TransactionType.transfer,
        category: food,
        source: wallet,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not transfer to the same account', () {
      final transaction = Transaction(
        id: 1,
        name: 'Transfer',
        amount: 20,
        transactionType: TransactionType.transfer,
        category: food,
        source: wallet,
        destination: wallet,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not add an expense when balance is insufficient', () {
      final transaction = Transaction(
        id: 1,
        name: 'Shopping',
        amount: 200,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should transfer money between two accounts', () {
      final savingGoal = SavingGoal(
        id: 1,
        name: 'New Phone',
        targetAmount: 200,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      final transfer = Transaction(
        id: 1,
        name: 'Save for phone',
        amount: 40,
        transactionType: TransactionType.transfer,
        category: food,
        source: wallet,
        destination: savingGoal,
      );

      service.addTransaction(transaction: transfer);

      expect(wallet.balance, 60);
      expect(savingGoal.balance, 40);
    });
  });

  group('Remove Transaction', () {
    test('should remove an expense and return money to wallet', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);
      service.removeTransaction(transactionId: 1);

      expect(service.viewAllTransactions(), isEmpty);
      expect(wallet.balance, 100);
    });

    test('should remove income and reverse the wallet balance', () {
      final income = Transaction(
        id: 1,
        name: 'Salary',
        amount: 50,
        transactionType: TransactionType.income,
        category: salary,
        source: wallet,
      );

      service.addTransaction(transaction: income);
      service.removeTransaction(transactionId: 1);

      expect(wallet.balance, 100);
      expect(service.viewAllTransactions(), isEmpty);
    });

    test('should not remove a transaction that does not exist', () {
      expect(
        () => service.removeTransaction(transactionId: 99),
        throwsException,
      );
    });

    test('should not remove a transaction older than 24 hours', () {
      final oldExpense = Transaction(
        id: 1,
        name: 'Old Expense',
        amount: 20,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
        createdAt: DateTime.now().subtract(const Duration(hours: 25)),
      );

      service.addTransaction(transaction: oldExpense);

      expect(
        () => service.removeTransaction(transactionId: 1),
        throwsException,
      );
    });

    test('should not remove income when wallet balance is insufficient', () {
      final income = Transaction(
        id: 1,
        name: 'Salary',
        amount: 50,
        transactionType: TransactionType.income,
        category: salary,
        source: wallet,
      );

      service.addTransaction(transaction: income);

      // Spend the money after receiving income.
      wallet.withdraw(140);

      expect(
        () => service.removeTransaction(transactionId: 1),
        throwsException,
      );
    });
  });

  group('Update Transaction', () {
    test('should update transaction name and category', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);

      final updatedExpense = Transaction(
        id: 1,
        name: 'Dinner',
        amount: 30,
        transactionType: TransactionType.expense,
        category: salary,
        source: wallet,
      );

      service.updateTransaction(transaction: updatedExpense);

      expect(service.viewAllTransactions().first.name, 'Dinner');
      expect(
        service.viewAllTransactions().first.category.name,
        'Salary',
      );
    });

    test('should not update a transaction that does not exist', () {
      final transaction = Transaction(
        id: 99,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      expect(
        () => service.updateTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not update with an empty category name', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);

      final invalidExpense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: Category(name: ''),
        source: wallet,
      );

      expect(
        () => service.updateTransaction(transaction: invalidExpense),
        throwsException,
      );
    });

    test('should not update a transaction with a future date', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);

      final invalidExpense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
        createdAt: DateTime.now().add(const Duration(days: 1)),
      );

      expect(
        () => service.updateTransaction(transaction: invalidExpense),
        throwsException,
      );
    });

    test('should not change the transaction amount', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);

      final updatedExpense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 50,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      expect(
        () => service.updateTransaction(transaction: updatedExpense),
        throwsException,
      );
    });
  });

  group('View Transactions', () {
    test('should return all transactions', () {
      final expense = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: expense);

      expect(service.viewAllTransactions().length, 1);
    });

    test('should return total income', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Salary',
          amount: 80,
          transactionType: TransactionType.income,
          category: salary,
          source: wallet,
        ),
      );

      expect(service.getTotalIncome(), 80);
    });

    test('should return total expense', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 20,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      expect(service.getTotalExpense(), 20);
    });

    test('should return expenses by category', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 20,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Dinner',
          amount: 10,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      final result = service.viewExpensesByCategory(
        categoryName: ' FOOD ',
      );

      expect(result.length, 2);
    });

    test('should return an empty list when category has no expenses', () {
      expect(
        service.viewExpensesByCategory(categoryName: 'Travel'),
        isEmpty,
      );
    });

    test('should return expense total by category', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 20,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Dinner',
          amount: 10,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      expect(
        service.getExpenseTotalsByCategory(categoryName: 'food'),
        {'food': 30},
      );
    });

    test('should not search with an empty category name', () {
      expect(
        () => service.viewExpensesByCategory(categoryName: '  '),
        throwsException,
      );
    });
  });
}