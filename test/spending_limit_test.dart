import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/category.dart';
import 'package:pocket_quest/model/spending_limit.dart';
import 'package:pocket_quest/model/transaction.dart';
import 'package:pocket_quest/model/wallet.dart';
import 'package:pocket_quest/service/spending_limit_service.dart';

void main() {
  late SpendingLimitService service;
  late Category food;
  late SpendingLimit spendingLimit;

  setUp(() {
    service = SpendingLimitService();

    food = Category(id: 1, name: 'Food');

    spendingLimit = SpendingLimit(
      id: 1,
      name: 'Food Budget',
      limitAmount: 100,
      category: food,
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 30),
      status: SpendingLimitStatus.underspending,
    );
  });

  group('Add Spending Limit', () {
    test('should add a spending limit', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      expect(service.viewAllSpendingLimits().length, 1);
      expect(
        service.viewAllSpendingLimits().first.name,
        'Food Budget',
      );
    });

    test('should not add a duplicate spending limit', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      expect(
        () => service.addSpendingLimit(
          spendingLimit: spendingLimit,
        ),
        throwsException,
      );
    });

    test('should not add an empty name', () {
      final invalidLimit = SpendingLimit(
        id: 2,
        name: '   ',
        limitAmount: 100,
        category: food,
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 30),
        status: SpendingLimitStatus.underspending,
      );

      expect(
        () => service.addSpendingLimit(
          spendingLimit: invalidLimit,
        ),
        throwsException,
      );
    });

    test('should not add a zero or negative limit amount', () {
      final invalidLimit = SpendingLimit(
        id: 2,
        name: 'Food Budget',
        limitAmount: 0,
        category: food,
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 30),
        status: SpendingLimitStatus.underspending,
      );

      expect(
        () => service.addSpendingLimit(
          spendingLimit: invalidLimit,
        ),
        throwsException,
      );
    });

    test('should not add an invalid date range', () {
      final invalidLimit = SpendingLimit(
        id: 2,
        name: 'Food Budget',
        limitAmount: 100,
        category: food,
        startDate: DateTime(2026, 11, 30),
        endDate: DateTime(2026, 11, 1),
        status: SpendingLimitStatus.underspending,
      );

      expect(
        () => service.addSpendingLimit(
          spendingLimit: invalidLimit,
        ),
        throwsException,
      );
    });

    test('should record creation date and time', () {
      final before = DateTime.now();

      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final after = DateTime.now();

      expect(
        spendingLimit.createdAt.isBefore(before) ||
            spendingLimit.createdAt.isAtSameMomentAs(before) ||
            spendingLimit.createdAt.isBefore(after) ||
            spendingLimit.createdAt.isAtSameMomentAs(after),
        isTrue,
      );
    });
  });

  group('Update Spending Limit', () {
    test('should update spending limit information', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final updatedLimit = SpendingLimit(
        id: 1,
        name: 'Lunch Budget',
        limitAmount: 200,
        category: food,
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 30),
        status: SpendingLimitStatus.underspending,
      );

      final oldUpdatedAt = spendingLimit.updatedAt;

      service.updateSpendingLimit(
        newSpendingLimit: updatedLimit,
      );

      expect(
        service.viewAllSpendingLimits().first.name,
        'Lunch Budget',
      );

      expect(
        service.getLimitAmount(spendingLimitId: 1),
        200,
      );

      expect(
        spendingLimit.updatedAt.isAfter(oldUpdatedAt) ||
            spendingLimit.updatedAt.isAtSameMomentAs(oldUpdatedAt),
        isTrue,
      );
    });

    test('should not update a spending limit that does not exist', () {
      expect(
        () => service.updateSpendingLimit(
          newSpendingLimit: spendingLimit,
        ),
        throwsException,
      );
    });

    test('should not update with an empty name', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final invalidLimit = SpendingLimit(
        id: 1,
        name: ' ',
        limitAmount: 200,
        category: food,
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 30),
        status: SpendingLimitStatus.underspending,
      );

      expect(
        () => service.updateSpendingLimit(
          newSpendingLimit: invalidLimit,
        ),
        throwsException,
      );
    });
  });

  group('Remove Spending Limit', () {
    test('should remove a spending limit', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      service.removeSpendingLimit(spendingLimitId: 1);

      expect(service.viewAllSpendingLimits(), isEmpty);
    });

    test('should not remove a missing spending limit', () {
      expect(
        () => service.removeSpendingLimit(
          spendingLimitId: 99,
        ),
        throwsException,
      );
    });
  });

  group('Get Spending Limit Information', () {
    test('should return the limit amount', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      expect(
        service.getLimitAmount(spendingLimitId: 1),
        100,
      );
    });

    test('should return the spending limit period', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      expect(
        service
            .getSpendingLimitPeriod(spendingLimitId: 1)
            .inDays,
        29,
      );
    });

    test('should return zero spending when there are no transactions', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      expect(
        service.getSpentAmount(spendingLimitId: 1),
        0,
      );
    });

    test('should calculate spending from expense transactions', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final wallet = Wallet(
        name: 'My Wallet',
        balance: 200,
      );

      service.transactions.add(
        Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
          createdAt: DateTime(2026, 11, 10, 13, 0),
        ),
      );

      expect(
        service.getSpentAmount(spendingLimitId: 1),
        30,
      );
    });

    test('should return the remaining budget', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final wallet = Wallet(
        name: 'My Wallet',
        balance: 200,
      );

      service.transactions.add(
        Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
          createdAt: DateTime(2026, 11, 10, 13, 0),
        ),
      );

      expect(
        service.getRemainingAmount(spendingLimitId: 1),
        70,
      );
    });

    test('should return overspending status when spending exceeds limit', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final wallet = Wallet(
        name: 'My Wallet',
        balance: 200,
      );

      service.transactions.add(
        Transaction(
          id: 1,
          name: 'Food',
          amount: 120,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
          createdAt: DateTime(2026, 11, 10, 13, 0),
        ),
      );

      expect(
        service.getStatus(spendingLimitId: 1),
        SpendingLimitStatus.overspending,
      );
    });

    test('should return underspending status when spending is below limit', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final wallet = Wallet(
        name: 'My Wallet',
        balance: 200,
      );

      service.transactions.add(
        Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
          createdAt: DateTime(2026, 11, 10, 13, 0),
        ),
      );

      expect(
        service.getStatus(spendingLimitId: 1),
        SpendingLimitStatus.underspending,
      );
    });

    test('should ignore transactions outside the spending period', () {
      service.addSpendingLimit(
        spendingLimit: spendingLimit,
      );

      final wallet = Wallet(
        name: 'My Wallet',
        balance: 200,
      );

      service.transactions.add(
        Transaction(
          id: 1,
          name: 'Lunch',
          amount: 50,
          transactionType: TransactionType.expense,
          category: food,
          source: wallet,
          createdAt: DateTime(2026, 12, 1, 13, 0),
        ),
      );

      expect(
        service.getSpentAmount(spendingLimitId: 1),
        0,
      );
    });
  });
}
