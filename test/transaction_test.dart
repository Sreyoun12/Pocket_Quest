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

    wallet = Wallet(name: 'My Wallet', balance: 200, currency: 'USD');

    food = Category(id: 1, name: 'Food');
    salary = Category(id: 2, name: 'Salary');
  });

  group('Transaction Service', () {
    test('should add an expense and update balance', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      expect(service.viewAllTransactions(), hasLength(1));
      expect(wallet.balance, 170);
    });

    test('should add income and update balance', () {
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

      expect(wallet.balance, 250);
    });

    test('should not add invalid transaction', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: ' ',
            amount: 30,
            transactionType: TransactionType.expense,
            category: food,
            source: wallet,
          ),
        ),
        throwsException,
      );

      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 2,
            name: 'Lunch',
            amount: 0,
            transactionType: TransactionType.expense,
            category: food,
            source: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should not add duplicate transaction ID', () {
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

    test('should transfer money between accounts', () {
      final goal = SavingGoal(
        id: 1,
        name: 'New Phone',
        targetAmount: 500,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Save money',
          amount: 40,
          transactionType: TransactionType.transfer,
          category: food,
          source: wallet,
          destination: goal,
        ),
      );

      expect(wallet.balance, 160);
      expect(goal.balance, 40);
    });

    test('should not transfer without destination', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Transfer',
            amount: 20,
            transactionType: TransactionType.transfer,
            category: food,
            source: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should update transaction name and category', () {
      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        category: food,
        source: wallet,
      );

      service.addTransaction(transaction: transaction);

      service.updateTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Dinner',
          amount: 30,
          transactionType: TransactionType.expense,
          category: salary,
          source: wallet,
        ),
      );

      expect(service.viewAllTransactions().first.name, 'Dinner');
      expect(service.viewAllTransactions().first.category.name, 'Salary');
    });

    test('should not update transaction amount', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      expect(
        () => service.updateTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Lunch',
            amount: 50,
            transactionType: TransactionType.expense,
            category: food,
            source: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should calculate total income and expense', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Salary',
          amount: 100,
          transactionType: TransactionType.income,
          category: salary,
          source: wallet,
        ),
      );

      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      expect(service.getTotalIncome(), 100);
      expect(service.getTotalExpense(), 30);
    });

    test('should filter transactions by category', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
        ),
      );

      final result = service.viewTransactionsByCategory(
        categoryName: ' food ',
      );

      expect(result, hasLength(1));
    });

    test('should filter transactions by type', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Salary',
          amount: 100,
          transactionType: TransactionType.income,
          category: salary,
          source: wallet,
        ),
      );

      final result = service.viewTransactionsByType(
        transactionType: TransactionType.income,
      );

      expect(result, hasLength(1));
    });
  });
}
