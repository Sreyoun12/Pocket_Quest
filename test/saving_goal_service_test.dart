import 'package:flutter_test/flutter_test.dart';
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
    goal = SavingGoal(
      id: 1,
      name: 'Get a new phone',
      currentBalance: 50,
      targetAmount: 200,
    );
  });

  group('Create Saving Goal', () {
    test('should create a saving goal', () {
      service.createSavingGoal(goal: goal);

      expect(service.viewAllSavingGoal(), contains(goal));
    });

    test('should reject duplicate IDs', () {
      service.createSavingGoal(goal: goal);

      expect(() => service.createSavingGoal(goal: goal), throwsException);
    });

    test('should reject invalid goal information', () {
      final invalidGoals = [
        SavingGoal(id: 2, name: ' ', targetAmount: 100),
        SavingGoal(id: 3, name: 'New Phone', targetAmount: 0),
        SavingGoal(
          id: 4,
          name: 'New Phone',
          targetAmount: 100,
          currentBalance: -10,
        ),
        SavingGoal(
          id: 5,
          name: 'New Phone',
          targetAmount: 100,
          currentBalance: 150,
        ),
      ];

      for (final invalidGoal in invalidGoals) {
        expect(
          () => service.createSavingGoal(goal: invalidGoal),
          throwsException,
        );
      }
    });
  });

  group('Update Saving Goal', () {
    test('should update goal name and target amount', () {
      service.createSavingGoal(goal: goal);

      final updatedGoal = SavingGoal(
        id: 1,
        name: 'Get a new laptop',
        targetAmount: 300,
        currentBalance: 50,
      );

      service.updateSavingGoal(goal: updatedGoal);

      expect(service.viewAllSavingGoal().first.name, 'Get a new laptop');
      expect(service.viewAllSavingGoal().first.targetAmount, 300);
      expect(service.viewAllSavingGoal().first.currentBalance, 50);
    });

    test('should reject updating a missing goal', () {
      expect(() => service.updateSavingGoal(goal: goal), throwsException);
    });

    test('should reject invalid updates', () {
      service.createSavingGoal(goal: goal);

      final invalidGoals = [
        SavingGoal(id: 1, name: '', targetAmount: 200, currentBalance: 50),
        SavingGoal(
          id: 1,
          name: 'New Phone',
          targetAmount: 0,
          currentBalance: 50,
        ),
        SavingGoal(
          id: 1,
          name: 'New Phone',
          targetAmount: 40,
          currentBalance: 50,
        ),
      ];

      for (final invalidGoal in invalidGoals) {
        expect(
          () => service.updateSavingGoal(goal: invalidGoal),
          throwsException,
        );
      }
    });

    test('should reject updating a completed goal', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed Goal',
        targetAmount: 100,
        currentBalance: 100,
        status: GoalStatus.completed,
      );

      service.createSavingGoal(goal: completedGoal);

      final updatedGoal = SavingGoal(
        id: 2,
        name: 'Updated Goal',
        targetAmount: 200,
        currentBalance: 100,
      );

      expect(
        () => service.updateSavingGoal(goal: updatedGoal),
        throwsException,
      );
    });
  });

  group('Remove Saving Goal', () {
    test('should remove an empty saving goal', () {
      final emptyGoal = SavingGoal(id: 2, name: 'New Phone', targetAmount: 200);

      service.createSavingGoal(goal: emptyGoal);
      service.removeSavingGoal(goalId: 2);

      expect(service.viewAllSavingGoal(), isEmpty);
    });

    test('should remove a funded goal that is not completed', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        currentBalance: 100,
        virtualBalance: 100,
      );
      service.addMoney(goalId: 1, amount: 25, source: wallet);

      service.removeSavingGoal(goalId: 1);

      expect(service.viewAllSavingGoal(), isNot(contains(goal)));
      expect(wallet.currentBalance, 100);
      expect(wallet.virtualBalance, 100);
      expect(transactionService.transactions, isEmpty);
    });

    test('should reject removing a missing goal', () {
      expect(() => service.removeSavingGoal(goalId: 99), throwsException);
    });

    test('should reject removing a completed goal', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed Goal',
        targetAmount: 100,
        currentBalance: 100,
        status: GoalStatus.completed,
      );

      service.createSavingGoal(goal: completedGoal);

      expect(() => service.removeSavingGoal(goalId: 2), throwsException);
    });
  });

  group('View Saving Goals', () {
    test('should return all saving goals', () {
      final secondGoal = SavingGoal(
        id: 2,
        name: 'Get a new laptop',
        targetAmount: 500,
      );

      service.createSavingGoal(goal: goal);
      service.createSavingGoal(goal: secondGoal);

      expect(service.viewAllSavingGoal(), hasLength(2));
    });

    test('should return an empty list', () {
      expect(service.viewAllSavingGoal(), isEmpty);
    });

    test('should find a goal by ID', () {
      service.createSavingGoal(goal: goal);

      expect(service.getSavingGoalOrNull(goalId: 1), same(goal));
      expect(service.getSavingGoalOrNull(goalId: 99), isNull);
    });

    test('should filter goals by status', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed',
        targetAmount: 100,
        currentBalance: 100,
        status: GoalStatus.completed,
      );
      service.createSavingGoal(goal: goal);
      service.createSavingGoal(goal: completedGoal);

      expect(
        service.filterGoalsByStatus(status: GoalStatus.completed),
        contains(completedGoal),
      );
      expect(service.getNotCompletedGoals(), contains(goal));
      expect(service.getCompletedGoals(), contains(completedGoal));
      expect(service.getGoalCountByStatus(status: GoalStatus.notCompleted), 1);
    });
  });

  group('Add Money', () {
    test('should transfer money into a goal', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        currentBalance: 100,
        virtualBalance: 100,
      );

      service.addMoney(goalId: 1, amount: 50, source: wallet);

      expect(goal.currentBalance, 100);
      expect(wallet.currentBalance, 100);
      expect(wallet.virtualBalance, 50);
      expect(transactionService.transactions, hasLength(1));
    });

    test('should reject zero or negative deposits', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        currentBalance: 100,
        virtualBalance: 100,
      );

      for (final amount in [0.0, -10.0]) {
        expect(
          () => service.addMoney(goalId: 1, amount: amount, source: wallet),
          throwsException,
        );
      }
    });

    test('should reject deposits exceeding the remaining target', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(
        name: 'My Wallet',
        currentBalance: 300,
        virtualBalance: 300,
      );

      expect(
        () => service.addMoney(goalId: 1, amount: 200, source: wallet),
        throwsException,
      );
    });

    test('should reject deposits for missing or completed goals', () {
      final wallet = Wallet(
        name: 'My Wallet',
        currentBalance: 100,
        virtualBalance: 100,
      );

      expect(
        () => service.addMoney(goalId: 99, amount: 10, source: wallet),
        throwsException,
      );

      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed',
        targetAmount: 100,
        currentBalance: 100,
        status: GoalStatus.completed,
      );

      service.createSavingGoal(goal: completedGoal);
      expect(
        () => service.addMoney(goalId: 2, amount: 10, source: wallet),
        throwsException,
      );
    });
  });

  group('Complete Goal', () {
    test('should complete a fully funded goal', () {
      final fundedGoal = SavingGoal(id: 2, name: 'Funded', targetAmount: 100);
      service.createSavingGoal(goal: fundedGoal);
      final wallet = Wallet(
        name: 'My Wallet',
        currentBalance: 100,
        virtualBalance: 100,
      );
      service.addMoney(goalId: 2, amount: 100, source: wallet);

      service.completeGoal(goalId: 2);

      expect(fundedGoal.status, GoalStatus.completed);
      expect(service.getCompletedGoals(), contains(fundedGoal));
      expect(wallet.currentBalance, 0);
      expect(
        transactionService.viewTransactionsByType(
          transactionType: TransactionType.expense,
        ),
        hasLength(1),
      );
    });

    test('should reject completing an underfunded goal', () {
      service.createSavingGoal(goal: goal);

      expect(() => service.completeGoal(goalId: 1), throwsException);
    });
  });
}
