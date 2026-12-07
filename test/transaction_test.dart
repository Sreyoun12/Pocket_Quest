import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/category.dart';
import 'package:pocket_quest/model/currency.dart';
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

    wallet = Wallet(name: 'My Wallet', balance: 100, currency: Currency.usd);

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

    test('should not add a transaction with an empty name', () {
      final transaction = Transaction(
        id: 1,
        name: '  ',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not add a transaction with an empty category', () {
      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: Category(name: '  '),
        source: wallet,
      );

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should not add a non-finite amount', () {
      for (final amount in [double.nan, double.infinity]) {
        final transaction = Transaction(
          id: 1,
          name: 'Income',
          amount: amount,
          transactionType: TransactionType.income,
          category: salary,
          source: wallet,
        );

        expect(
          () => service.addTransaction(transaction: transaction),
          throwsException,
        );
      }
    });

    test('should add an expense with a destination', () {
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

      service.addTransaction(transaction: transaction);

      expect(service.viewAllTransactions(), contains(transaction));
      expect(wallet.balance, 70);
      expect(savingGoal.balance, 0);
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

    test('should transfer between two USD wallets', () {
      final destination = Wallet(
        name: 'Destination',
        balance: 20,
        currency: Currency.usd,
      );

      service.addTransaction(
        transaction: Transaction(
          id: 10,
          name: 'USD transfer',
          amount: 10,
          transactionType: TransactionType.transfer,
          category: food,
          source: wallet,
          destination: destination,
        ),
      );

      expect(wallet.balance, 90);
      expect(destination.balance, 30);
    });

    test('should transfer USD to KHR and store converted amount', () {
      final destination = Wallet(
        name: 'KHR Wallet',
        balance: 1000,
        currency: Currency.khr,
      );

      service.addTransaction(
        transaction: Transaction(
          id: 11,
          name: 'USD to KHR',
          amount: 10,
          transactionType: TransactionType.transfer,
          category: food,
          source: wallet,
          destination: destination,
        ),
      );

      expect(wallet.balance, 90);
      expect(destination.balance, 41000);
      expect(destination.currency, Currency.khr);
      expect(service.transactions.single.convertedAmount, 40000);
      expect(service.transactions.single.exchangeRate, 4000);
    });

    test('should transfer KHR to USD and store converted amount', () {
      final source = Wallet(
        name: 'KHR Wallet',
        balance: 10000,
        currency: Currency.khr,
      );
      final destination = Wallet(
        name: 'USD Wallet',
        balance: 10,
        currency: Currency.usd,
      );

      service.addTransaction(
        transaction: Transaction(
          id: 12,
          name: 'KHR to USD',
          amount: 4000,
          transactionType: TransactionType.transfer,
          category: food,
          source: source,
          destination: destination,
        ),
      );

      expect(source.balance, 6000);
      expect(destination.balance, 11);
      expect(service.transactions.single.convertedAmount, 1);
      expect(service.transactions.single.exchangeRate, 0.00025);
    });

    test('failed cross-currency transfer leaves balances unchanged', () {
      final destination = Wallet(
        name: 'KHR Wallet',
        balance: 1000,
        currency: Currency.khr,
      );

      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 13,
            name: 'Failed transfer',
            amount: 200,
            transactionType: TransactionType.transfer,
            category: food,
            source: wallet,
            destination: destination,
          ),
        ),
        throwsException,
      );

      expect(wallet.balance, 100);
      expect(destination.balance, 1000);
      expect(service.transactions, isEmpty);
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
      expect(service.viewAllTransactions().first.category.name, 'Salary');
    });

    test('should not update a transaction that does not exist', () {
      final transaction = Transaction(
        id: 99,
        name: 'Missing',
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

    test('should not update a transaction without an ID', () {
      final transaction = Transaction(
        name: 'Missing',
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

    test('should view transactions by type', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Coffee',
          amount: 20,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );
      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Salary',
          amount: 50,
          transactionType: TransactionType.income,
          category: salary,
          source: wallet,
        ),
      );

      final expenses = service.viewTransactionsByType(
        transactionType: TransactionType.expense,
      );

      expect(expenses, hasLength(1));
      expect(expenses.single.transactionType, TransactionType.expense);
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

      final result = service.viewTransactionsByCategory(categoryName: ' FOOD ');

      expect(result.length, 2);
    });

    test('should return income by category', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Salary',
          amount: 50,
          transactionType: TransactionType.income,
          category: salary,
          source: wallet,
        ),
      );

      final result = service.viewIncomeByCategory(categoryName: ' salary ');

      expect(result, hasLength(1));
      expect(result.single.transactionType, TransactionType.income);
    });

    test('should return transfers by category', () {
      final savingGoal = SavingGoal(
        id: 1,
        name: 'New Phone',
        targetAmount: 200,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Save for phone',
          amount: 40,
          transactionType: TransactionType.transfer,
          category: food,
          source: wallet,
          destination: savingGoal,
        ),
      );

      final result = service.viewTransfersByCategory(categoryName: ' FOOD ');

      expect(result, hasLength(1));
      expect(result.single.transactionType, TransactionType.transfer);
    });

    test('should return an empty list when category has no expenses', () {
      expect(
        service.viewTransactionsByCategory(categoryName: 'Travel'),
        isEmpty,
      );
    });

    test('should not search with an empty category name', () {
      expect(
        () => service.viewTransactionsByCategory(categoryName: '  '),
        throwsException,
      );
    });
  });
}
