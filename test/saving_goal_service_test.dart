import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/saving_goal.dart';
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
      currentBalance: 50,
      targetAmount: 200,
      startDate: startDate,
      endDate: startDate.add(const Duration(days: 30)),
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
        SavingGoal(
          id: 2,
          name: ' ',
          targetAmount: 100,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        ),
        SavingGoal(
          id: 3,
          name: 'New Phone',
          targetAmount: 0,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        ),
        SavingGoal(
          id: 4,
          name: 'New Phone',
          targetAmount: 100,
          currentBalance: -10,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        ),
        SavingGoal(
          id: 5,
          name: 'New Phone',
          targetAmount: 100,
          currentBalance: 150,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        ),
        SavingGoal(
          id: 6,
          name: 'New Phone',
          targetAmount: 100,
          startDate: DateTime(2026, 12, 20),
          endDate: DateTime(2026, 12, 10),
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
    test('should update goal information', () {
      service.createSavingGoal(goal: goal);

      final updatedGoal = SavingGoal(
        id: 1,
        name: 'Get a new laptop',
        targetAmount: 300,
        currentBalance: 50,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      service.updateSavingGoal(goal: updatedGoal);

      expect(service.viewAllSavingGoal().first.name, 'Get a new laptop');
      expect(service.viewAllSavingGoal().first.targetAmount, 300);
    });

    test('should reject updating a missing goal', () {
      expect(() => service.updateSavingGoal(goal: goal), throwsException);
    });

    test('should reject invalid updates', () {
      service.createSavingGoal(goal: goal);

      final invalidGoals = [
        SavingGoal(
          id: 1,
          name: '',
          targetAmount: 200,
          currentBalance: 50,
          startDate: goal.startDate,
          endDate: goal.endDate,
        ),
        SavingGoal(
          id: 1,
          name: 'New Phone',
          targetAmount: 0,
          currentBalance: 50,
          startDate: goal.startDate,
          endDate: goal.endDate,
        ),
        SavingGoal(
          id: 1,
          name: 'New Phone',
          targetAmount: 40,
          currentBalance: 50,
          startDate: goal.startDate,
          endDate: goal.endDate,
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
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.createSavingGoal(goal: completedGoal);

      final updatedGoal = SavingGoal(
        id: 2,
        name: 'Updated Goal',
        targetAmount: 200,
        currentBalance: 100,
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
    test('should remove an empty saving goal', () {
      final emptyGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 200,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      service.createSavingGoal(goal: emptyGoal);
      service.removeSavingGoal(goalId: 2);

      expect(service.viewAllSavingGoal(), isEmpty);
    });

    test('should reject removing a funded goal', () {
      service.createSavingGoal(goal: goal);

      expect(() => service.removeSavingGoal(goalId: 1), throwsException);
      expect(service.viewAllSavingGoal(), contains(goal));
      expect(goal.currentBalance, 50);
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
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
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
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 60)),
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
  });

  group('Goal Period', () {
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

  group('Add Money', () {
    test('should transfer money into a goal', () {
      goal.currentBalance = 50;
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(name: 'My Wallet', balance: 100);

      service.addMoney(goalId: 1, amount: 50, source: wallet);

      expect(goal.currentBalance, 100);
      expect(wallet.balance, 50);
      expect(transactionService.transactions, hasLength(1));
    });

    test('should reject zero or negative deposits', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(name: 'My Wallet', balance: 100);

      for (final amount in [0.0, -10.0]) {
        expect(
          () => service.addMoney(goalId: 1, amount: amount, source: wallet),
          throwsException,
        );
      }
    });

    test('should reject deposits exceeding the remaining target', () {
      service.createSavingGoal(goal: goal);
      final wallet = Wallet(name: 'My Wallet', balance: 300);

      expect(
        () => service.addMoney(goalId: 1, amount: 200, source: wallet),
        throwsException,
      );
    });

    test('should reject deposits for missing or completed goals', () {
      final wallet = Wallet(name: 'My Wallet', balance: 100);

      expect(
        () => service.addMoney(goalId: 99, amount: 10, source: wallet),
        throwsException,
      );

      final completedGoal = SavingGoal(
        id: 2,
        name: 'Completed',
        targetAmount: 100,
        currentBalance: 100,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.createSavingGoal(goal: completedGoal);
      expect(
        () => service.addMoney(goalId: 2, amount: 10, source: wallet),
        throwsException,
      );
    });
  });
}
