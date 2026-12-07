import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/category.dart';
import 'package:pocket_quest/model/currency.dart';
import 'package:pocket_quest/model/saving_goal.dart';
import 'package:pocket_quest/model/transaction.dart';
import 'package:pocket_quest/model/wallet.dart';
import 'package:pocket_quest/service/saving_goal_service.dart';
import 'package:pocket_quest/service/transaction_service.dart';

void main() {
  late SavingGoalService service;
  late TransactionService transactionService;
  late SavingGoal goal;

  setUp(() {
    transactionService = TransactionService();
    service = SavingGoalService(transactionService: transactionService);

    final startDate = DateTime.now();

    goal = SavingGoal(
      id: 1,
      name: 'Get a new phone',
      targetAmount: 200,
      balance: 50,
      startDate: startDate,
      endDate: startDate.add(const Duration(days: 30)),
    );
  });

  group('Create Saving Goal', () {
    test('should add a saving goal', () {
      service.createSavingGoal(goal: goal);

      expect(service.viewAllSavingGoal().length, 1);
      expect(service.viewAllSavingGoal().first.name, 'Get a new phone');
    });

    test('should not add a duplicate goal ID', () {
      service.createSavingGoal(goal: goal);

      expect(() => service.createSavingGoal(goal: goal), throwsException);
    });

    test('should not add an empty goal name', () {
      final invalidGoal = SavingGoal(
        id: 2,
        name: ' ',
        targetAmount: 100,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      expect(
        () => service.createSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not add a target amount of zero', () {
      final invalidGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 0,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      expect(
        () => service.createSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not add a negative current balance', () {
      final invalidGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 100,
        balance: -10,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      expect(
        () => service.createSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not add a balance greater than target amount', () {
      final invalidGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 100,
        balance: 150,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      expect(
        () => service.createSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not add an invalid date range', () {
      final invalidGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 100,
        startDate: DateTime(2026, 12, 20),
        endDate: DateTime(2026, 12, 10),
      );

      expect(
        () => service.createSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });
  });

  group('Update Saving Goal', () {
    test('should update goal information', () {
      service.createSavingGoal(goal: goal);

      final updatedGoal = SavingGoal(
        id: 1,
        name: 'Get a new laptop',
        targetAmount: 300,
        balance: 50,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      service.updateSavingGoal(goal: updatedGoal);

      expect(service.viewAllSavingGoal().first.name, 'Get a new laptop');
      expect(service.viewAllSavingGoal().first.targetAmount, 300);
    });

    test('should not update a goal that does not exist', () {
      expect(() => service.updateSavingGoal(goal: goal), throwsException);
    });

    test('should not update with an empty name', () {
      service.createSavingGoal(goal: goal);

      final invalidGoal = SavingGoal(
        id: 1,
        name: '',
        targetAmount: 200,
        balance: 50,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      expect(
        () => service.updateSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not update with a zero target amount', () {
      service.createSavingGoal(goal: goal);

      final invalidGoal = SavingGoal(
        id: 1,
        name: 'New Phone',
        targetAmount: 0,
        balance: 50,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      expect(
        () => service.updateSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not update target amount below current balance', () {
      service.createSavingGoal(goal: goal);

      final invalidGoal = SavingGoal(
        id: 1,
        name: 'New Phone',
        targetAmount: 40,
        balance: 50,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      expect(
        () => service.updateSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });

    test('should not update a completed goal', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed Goal',
        targetAmount: 100,
        balance: 100,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.createSavingGoal(goal: completedGoal);

      final updatedGoal = SavingGoal(
        id: 2,
        name: 'Updated Goal',
        targetAmount: 200,
        balance: 100,
        startDate: completedGoal.startDate,
        endDate: completedGoal.endDate,
      );

      expect(
        () => service.updateSavingGoal(goal: updatedGoal),
        throwsException,
      );
    });
  });

  group('Remove Saving Goal', () {
    test('should remove a saving goal', () {
      final emptyGoal = SavingGoal(
        id: 1,
        name: 'Get a new phone',
        targetAmount: 200,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      service.createSavingGoal(goal: emptyGoal);
      service.removeSavingGoal(goalId: 1);

      expect(service.viewAllSavingGoal(), isEmpty);
    });

    test('should refund contributions to their original accounts', () {
      final startDate = DateTime.now();
      final fundedGoal = SavingGoal(
        id: 2,
        name: 'Travel Fund',
        targetAmount: 100,
        startDate: startDate,
        endDate: startDate.add(const Duration(days: 30)),
      );
      final cash = Wallet(name: 'Cash', balance: 100, currency: Currency.usd);
      final bank = Wallet(
        name: 'ABA Bank',
        balance: 100,
        currency: Currency.usd,
      );

      service.createSavingGoal(goal: fundedGoal);
      service.addMoney(goalId: fundedGoal.id!, amount: 25, source: cash);
      service.addMoney(goalId: fundedGoal.id!, amount: 50, source: bank);

      service.removeSavingGoal(goalId: fundedGoal.id!);

      expect(service.viewAllSavingGoal(), isEmpty);
      expect(fundedGoal.balance, 0);
      expect(cash.balance, 100);
      expect(bank.balance, 100);
      expect(transactionService.transactions, hasLength(4));
      expect(transactionService.transactions[2].destination, same(cash));
      expect(transactionService.transactions[2].amount, 25);
      expect(transactionService.transactions[3].destination, same(bank));
      expect(transactionService.transactions[3].amount, 50);
    });

    test(
      'should not delete a funded goal without matching transfer history',
      () {
        service.createSavingGoal(goal: goal);

        expect(() => service.removeSavingGoal(goalId: 1), throwsException);

        expect(service.viewAllSavingGoal(), contains(goal));
        expect(goal.balance, 50);
      },
    );

    test(
      'should not partially refund when history does not match the balance',
      () {
        final cash = Wallet(name: 'Cash', balance: 100, currency: Currency.usd);
        service.createSavingGoal(goal: goal);
        transactionService.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Cash contribution',
            amount: 30,
            transactionType: TransactionType.transfer,
            category: Category(name: 'Savings'),
            source: cash,
            destination: goal,
          ),
        );

        expect(
          () => service.removeSavingGoal(goalId: goal.id!),
          throwsException,
        );

        expect(service.viewAllSavingGoal(), contains(goal));
        expect(transactionService.transactions, hasLength(1));
        expect(cash.balance, 70);
        expect(goal.balance, 80);
      },
    );

    test('should not remove a goal that does not exist', () {
      expect(() => service.removeSavingGoal(goalId: 99), throwsException);
    });
  });

  group('View Saving Goals', () {
    test('should return all saving goals', () {
      final secondGoal = SavingGoal(
        id: 2,
        name: 'Get a new laptop',
        targetAmount: 500,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 60)),
      );

      service.createSavingGoal(goal: goal);
      service.createSavingGoal(goal: secondGoal);

      expect(service.viewAllSavingGoal().length, 2);
    });

    test('should return an empty list when there are no goals', () {
      expect(service.viewAllSavingGoal(), isEmpty);
    });
  });

  group('Get Saving Goal Information', () {
    test('should return the current balance', () {
      service.createSavingGoal(goal: goal);

      expect(service.getCurrentBalance(goalId: 1), 50);
    });

    test('should return progress status', () {
      service.createSavingGoal(goal: goal);

      expect(service.getGoalStatus(goalId: 1), GoalStatus.progress);
    });

    test('should return complete status after reaching the target', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 100,
        balance: 100,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.createSavingGoal(goal: completedGoal);

      expect(service.getGoalStatus(goalId: 2), GoalStatus.complete);
    });

    test('should remain complete after its end date', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed Goal',
        targetAmount: 100,
        balance: 100,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 2, 1),
      );

      service.createSavingGoal(goal: completedGoal);

      expect(service.getGoalStatus(goalId: 2), GoalStatus.complete);
    });

    test('should return overdue status', () {
      final overdueGoal = SavingGoal(
        id: 3,
        name: 'Old Goal',
        targetAmount: 100,
        balance: 20,
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 30),
      );

      service.createSavingGoal(goal: overdueGoal);

      expect(service.getGoalStatus(goalId: 3), GoalStatus.overdue);
    });

    test('should return the goal period', () {
      final startDate = DateTime(2026, 12, 1);

      final periodGoal = SavingGoal(
        id: 4,
        name: 'New Goal',
        targetAmount: 100,
        startDate: startDate,
        endDate: startDate.add(const Duration(days: 30)),
      );

      service.createSavingGoal(goal: periodGoal);

      expect(service.getGoalPeriod(goalId: 4), const Duration(days: 30));
    });
  });

  group('Add Money and Transfer', () {
    test('should transfer money into a goal', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        balance: 100,
        currency: Currency.usd,
      );

      service.addMoney(goalId: 1, amount: 50, source: wallet);

      expect(service.getCurrentBalance(goalId: 1), 100);
      expect(wallet.balance, 50);
      expect(transactionService.transactions, hasLength(1));
    });

    test('should not deposit zero or negative amount', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        balance: 100,
        currency: Currency.usd,
      );

      expect(
        () => service.addMoney(goalId: 1, amount: 0, source: wallet),
        throwsException,
      );
    });

    test('should not deposit more than the remaining target', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        balance: 300,
        currency: Currency.usd,
      );

      expect(
        () => service.addMoney(goalId: 1, amount: 200, source: wallet),
        throwsException,
      );
    });

    test('should transfer money out of a goal', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        balance: 0,
        currency: Currency.usd,
      );

      transactionService.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Transfer from goal',
          amount: 20,
          transactionType: TransactionType.transfer,
          category: Category(name: 'Savings'),
          source: goal,
          destination: wallet,
        ),
      );

      expect(service.getCurrentBalance(goalId: 1), 30);
      expect(wallet.balance, 20);
    });

    test('should not transfer out more than the current balance', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        balance: 0,
        currency: Currency.usd,
      );

      expect(
        () => transactionService.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Transfer from goal',
            amount: 100,
            transactionType: TransactionType.transfer,
            category: Category(name: 'Savings'),
            source: goal,
            destination: wallet,
          ),
        ),
        throwsException,
      );
    });

    test('should not transfer zero or negative amount out of a goal', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        balance: 0,
        currency: Currency.usd,
      );

      expect(
        () => transactionService.addTransaction(
          transaction: Transaction(
            id: 1,
            name: 'Transfer from goal',
            amount: 0,
            transactionType: TransactionType.transfer,
            category: Category(name: 'Savings'),
            source: goal,
            destination: wallet,
          ),
        ),
        throwsException,
      );
    });
  });
}
