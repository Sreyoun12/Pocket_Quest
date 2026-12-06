import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/saving_goal.dart';
import 'package:pocket_quest/service/saving_goal_service.dart';

void main() {
  late SavingGoalService service;
  late SavingGoal goal;

  setUp(() {
    service = SavingGoalService();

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

  group('Add Saving Goal', () {
    test('should add a saving goal', () {
      service.addSavingGoal(goal: goal);

      expect(service.viewAllSavingGoal().length, 1);
      expect(service.viewAllSavingGoal().first.name, 'Get a new phone');
    });

    test('should not add a duplicate goal ID', () {
      service.addSavingGoal(goal: goal);

      expect(
        () => service.addSavingGoal(goal: goal),
        throwsException,
      );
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
        () => service.addSavingGoal(goal: invalidGoal),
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
        () => service.addSavingGoal(goal: invalidGoal),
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
        () => service.addSavingGoal(goal: invalidGoal),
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
        () => service.addSavingGoal(goal: invalidGoal),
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
        () => service.addSavingGoal(goal: invalidGoal),
        throwsException,
      );
    });
  });

  group('Update Saving Goal', () {
    test('should update goal information', () {
      service.addSavingGoal(goal: goal);

      final updatedGoal = SavingGoal(
        id: 1,
        name: 'Get a new laptop',
        targetAmount: 300,
        balance: 50,
        startDate: goal.startDate,
        endDate: goal.endDate,
      );

      service.updateSavingGoal(goal: updatedGoal);

      expect(
        service.viewAllSavingGoal().first.name,
        'Get a new laptop',
      );
      expect(
        service.viewAllSavingGoal().first.targetAmount,
        300,
      );
    });

    test('should not update a goal that does not exist', () {
      expect(
        () => service.updateSavingGoal(goal: goal),
        throwsException,
      );
    });

    test('should not update with an empty name', () {
      service.addSavingGoal(goal: goal);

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
      service.addSavingGoal(goal: goal);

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
      service.addSavingGoal(goal: goal);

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

      service.addSavingGoal(goal: completedGoal);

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
      service.addSavingGoal(goal: goal);
      service.removeSavingGoal(goalId: 1);

      expect(service.viewAllSavingGoal(), isEmpty);
    });

    test('should not remove a goal that does not exist', () {
      expect(
        () => service.removeSavingGoal(goalId: 99),
        throwsException,
      );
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

      service.addSavingGoal(goal: goal);
      service.addSavingGoal(goal: secondGoal);

      expect(service.viewAllSavingGoal().length, 2);
    });

    test('should return an empty list when there are no goals', () {
      expect(service.viewAllSavingGoal(), isEmpty);
    });
  });

  group('Get Saving Goal Information', () {
    test('should return the current balance', () {
      service.addSavingGoal(goal: goal);

      expect(service.getCurrentBalance(goalId: 1), 50);
    });

    test('should return progress status', () {
      service.addSavingGoal(goal: goal);

      expect(
        service.getGoalStatus(goalId: 1),
        GoalStatus.progress,
      );
    });

    test('should return complete status', () {
      final completedGoal = SavingGoal(
        id: 2,
        name: 'New Phone',
        targetAmount: 100,
        balance: 100,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );

      service.addSavingGoal(goal: completedGoal);

      expect(
        service.getGoalStatus(goalId: 2),
        GoalStatus.complete,
      );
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

      service.addSavingGoal(goal: overdueGoal);

      expect(
        service.getGoalStatus(goalId: 3),
        GoalStatus.overdue,
      );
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

      service.addSavingGoal(goal: periodGoal);

      expect(
        service.getGoalPeriod(goalId: 4),
        const Duration(days: 30),
      );
    });
  });

  group('Deposit and Withdraw', () {
    test('should deposit money into a goal', () {
      service.addSavingGoal(goal: goal);

      service.deposit(goalId: 1, amount: 50);

      expect(service.getCurrentBalance(goalId: 1), 100);
    });

    test('should not deposit zero or negative amount', () {
      service.addSavingGoal(goal: goal);

      expect(
        () => service.deposit(goalId: 1, amount: 0),
        throwsException,
      );
    });

    test('should not deposit more than the remaining target', () {
      service.addSavingGoal(goal: goal);

      expect(
        () => service.deposit(goalId: 1, amount: 200),
        throwsException,
      );
    });

    test('should withdraw money from a goal', () {
      service.addSavingGoal(goal: goal);

      service.withdraw(goalId: 1, amount: 20);

      expect(service.getCurrentBalance(goalId: 1), 30);
    });

    test('should not withdraw more than the current balance', () {
      service.addSavingGoal(goal: goal);

      expect(
        () => service.withdraw(goalId: 1, amount: 100),
        throwsException,
      );
    });

    test('should not withdraw zero or negative amount', () {
      service.addSavingGoal(goal: goal);

      expect(
        () => service.withdraw(goalId: 1, amount: 0),
        throwsException,
      );
    });
  });
}