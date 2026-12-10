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
    wallet = Wallet(
      name: 'My Wallet',
      currentBalance: 200,
      virtualBalance: 200,
    );
    food = Category(id: 1, name: 'Food');
    salary = Category(id: 2, name: 'Salary');
  });

  group('Add Transaction', () {
    test('should add an expense and update balances', () {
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
      expect(wallet.currentBalance, 170);
      expect(wallet.virtualBalance, 170);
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

      expect(wallet.currentBalance, 250);
      expect(wallet.virtualBalance, 250);
    });

    test('should reject invalid transaction names and amounts', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: ' ',
            amount: 30,
            transactionType: TransactionType.expense,
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );

      for (final amount in [0.0, -10.0, double.infinity]) {
        expect(
          () => service.addTransaction(
            transaction: Transaction(
              id: 2,
              name: 'Lunch',
              amount: amount,
              transactionType: TransactionType.expense,
              sourceWallet: wallet,
            ),
          ),
          throwsException,
        );
      }
    });

    test('should reject empty categories', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Lunch',
            amount: 30,
            transactionType: TransactionType.expense,
            category: Category(name: ' '),
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should reject duplicate transaction IDs', () {
      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        sourceWallet: wallet,
      );

      service.addTransaction(transaction: transaction);

      expect(
        () => service.addTransaction(transaction: transaction),
        throwsException,
      );
    });

    test('should transfer money between wallets', () {
      final destination = Wallet(
        name: 'Savings',
        currentBalance: 50,
        virtualBalance: 50,
      );

      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Transfer',
          amount: 40,
          transactionType: TransactionType.transfer,
          sourceWallet: wallet,
          destinationWallet: destination,
        ),
      );

      expect(wallet.currentBalance, 160);
      expect(wallet.virtualBalance, 160);
      expect(destination.currentBalance, 90);
      expect(destination.virtualBalance, 90);
    });

    test('should transfer money to a saving goal', () {
      final goal = SavingGoal(id: 1, name: 'New Phone', targetAmount: 500);

      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Save money',
          amount: 40,
          transactionType: TransactionType.transfer,
          sourceWallet: wallet,
          savingGoalDestination: goal,
        ),
      );

      expect(wallet.currentBalance, 200);
      expect(wallet.virtualBalance, 160);
      expect(goal.currentBalance, 40);
    });

    test('should not spend money already allocated to a saving goal', () {
      final goal = SavingGoal(id: 1, name: 'New Phone', targetAmount: 500);
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Save money',
          amount: 150,
          transactionType: TransactionType.transfer,
          sourceWallet: wallet,
          savingGoalDestination: goal,
        ),
      );

      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 2,
            name: 'Expense',
            amount: 100,
            transactionType: TransactionType.expense,
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );
      expect(wallet.currentBalance, 200);
      expect(wallet.virtualBalance, 50);
      expect(goal.currentBalance, 150);
    });

    test('should reject transfer exceeding virtual balance', () {
      final goal = SavingGoal(id: 1, name: 'New Phone', targetAmount: 500);

      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Save money',
            amount: 300,
            transactionType: TransactionType.transfer,
            sourceWallet: wallet,
            savingGoalDestination: goal,
          ),
        ),
        throwsException,
      );
    });

    test('should reject transfer without destination', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Transfer',
            amount: 20,
            transactionType: TransactionType.transfer,
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should reject transfer to the same wallet', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Transfer',
            amount: 20,
            transactionType: TransactionType.transfer,
            sourceWallet: wallet,
            destinationWallet: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should reject a transfer with multiple destinations', () {
      expect(
        () => service.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Ambiguous transfer',
            amount: 20,
            transactionType: TransactionType.transfer,
            sourceWallet: wallet,
            destinationWallet: Wallet(
              name: 'Savings',
              currentBalance: 0,
              virtualBalance: 0,
            ),
            savingGoalDestination: SavingGoal(
              id: 1,
              name: 'Phone',
              targetAmount: 100,
            ),
          ),
        ),
        throwsException,
      );
      expect(wallet.currentBalance, 200);
      expect(wallet.virtualBalance, 200);
      expect(service.viewAllTransactions(), isEmpty);
    });
  });

  group('Update Transaction', () {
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

    test('should reject invalid update names', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          sourceWallet: wallet,
        ),
      );

      expect(
        () => service.updateTransaction(
          transaction: Transaction(
            id: 1,
            name: ' ',
            amount: 30,
            transactionType: TransactionType.expense,
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should reject missing and changed transaction details', () {
      expect(
        () => service.updateTransaction(
          transaction: Transaction(
            id: 99,
            name: 'Lunch',
            amount: 30,
            transactionType: TransactionType.expense,
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );

      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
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
            sourceWallet: wallet,
          ),
        ),
        throwsException,
      );
    });
  });

  group('View Transactions', () {
    test('should return all transactions without allowing mutation', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          sourceWallet: wallet,
        ),
      );

      final result = service.viewAllTransactions();
      expect(result, hasLength(1));
      expect(() => result.clear(), throwsUnsupportedError);
      expect(result.first.id, 1);
    });

    test('should find a transaction by ID', () {
      final transaction = Transaction(
        id: 1,
        name: 'Lunch',
        amount: 30,
        transactionType: TransactionType.expense,
        sourceWallet: wallet,
      );
      service.addTransaction(transaction: transaction);

      expect(
        service.findTransactionOrNull(transactionId: 1),
        same(transaction),
      );
      expect(service.findTransactionOrNull(transactionId: 99), isNull);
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
  });

  group('Category Filters', () {
    test('should filter expense transactions by category', () {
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
        service.viewTransactionsByCategory(categoryName: ' food '),
        hasLength(1),
      );
      expect(
        service.viewTransactionsByCategory(categoryName: ' salary '),
        isEmpty,
      );
    });

    test('should filter income and transfer categories', () {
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

      expect(
        service.viewIncomeByCategory(categoryName: ' salary '),
        hasLength(1),
      );
      expect(
        service.viewTransfersByCategory(categoryName: ' salary '),
        isEmpty,
      );
      expect(
        () => service.viewTransactionsByCategory(categoryName: ' '),
        throwsException,
      );
    });
  });

  group('Transaction Totals', () {
    test('should calculate total income and expense', () {
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Salary',
          amount: 100,
          transactionType: TransactionType.income,
          sourceWallet: wallet,
        ),
      );
      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          sourceWallet: wallet,
        ),
      );

      expect(service.getTotalIncome(), 100);
      expect(service.getTotalExpense(), 30);
    });

    test('should calculate monthly income and expense', () {
      final date = DateTime(2026, 4, 15);
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Salary',
          amount: 100,
          transactionType: TransactionType.income,
          sourceWallet: wallet,
          createdAt: date,
        ),
      );
      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          sourceWallet: wallet,
          createdAt: date,
        ),
      );

      expect(service.getMonthlyIncome(4, 2026), 100);
      expect(service.getMonthlyExpense(4, 2026), 30);
      expect(service.getMonthlyIncome(5, 2026), 0);
    });
  });

  group('Remove Transactions by Goal', () {
    test('should remove all transactions for a saving goal', () {
      final goal = SavingGoal(id: 1, name: 'New Phone', targetAmount: 500);
      for (final id in [1, 2]) {
        service.addTransaction(
          transaction: Transaction(
            id: id,
            name: 'Save money',
            amount: 20,
            transactionType: TransactionType.transfer,
            sourceWallet: wallet,
            savingGoalDestination: goal,
          ),
        );
      }

      service.removeTransactionsByGoal(goalId: 1);

      expect(service.viewAllTransactions(), isEmpty);
    });

    test('should keep transactions belonging to another goal', () {
      final firstGoal = SavingGoal(id: 1, name: 'Phone', targetAmount: 500);
      final secondGoal = SavingGoal(id: 2, name: 'Laptop', targetAmount: 500);
      service.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Phone',
          amount: 20,
          transactionType: TransactionType.transfer,
          sourceWallet: wallet,
          savingGoalDestination: firstGoal,
        ),
      );
      service.addTransaction(
        transaction: Transaction(
          id: 2,
          name: 'Laptop',
          amount: 20,
          transactionType: TransactionType.transfer,
          sourceWallet: wallet,
          savingGoalDestination: secondGoal,
        ),
      );

      service.removeTransactionsByGoal(goalId: 1);

      expect(service.viewAllTransactions(), hasLength(1));
      expect(service.viewAllTransactions().first.savingGoalDestination?.id, 2);
    });
  });
}
