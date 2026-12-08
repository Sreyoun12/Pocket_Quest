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

    wallet = Wallet(name: 'My Wallet', balance: 200);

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
          sourceWallet: wallet,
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
          sourceWallet: wallet,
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
            sourceWallet: wallet,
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
            sourceWallet: wallet,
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
        sourceWallet: wallet,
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
          sourceWallet: wallet,
          savingGoalDestination: goal,
        ),
      );

      expect(wallet.balance, 160);
      expect(goal.currentBalance, 40);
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
            sourceWallet: wallet,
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
        sourceWallet: wallet,
      );

      service.addTransaction(transaction: transaction);

      service.updateTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Dinner',
          amount: 30,
          transactionType: TransactionType.expense,
          category: salary,
          sourceWallet: wallet,
        ),
      );

      expect(service.viewAllTransactions().first.name, 'Dinner');
      expect(service.viewAllTransactions().first.category?.name, 'Salary');
    });

    test('should not update transaction amount', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          sourceWallet: wallet,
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
            sourceWallet: wallet,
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
          sourceWallet: wallet,
        ),
      );

      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          sourceWallet: wallet,
        ),
      );

      expect(
        service.viewTransactionsByType(transactionType: TransactionType.income),
        hasLength(1),
      );
      expect(
        service.viewTransactionsByType(
          transactionType: TransactionType.expense,
        ),
        hasLength(1),
      );
    });

    test('should filter transactions by category', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          sourceWallet: wallet,
        ),
      );

      final result = service.viewTransactionsByCategory(categoryName: ' food ');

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
          sourceWallet: wallet,
        ),
      );

      final result = service.viewTransactionsByType(
        transactionType: TransactionType.income,
      );

      expect(result, hasLength(1));
    });
  });
}
