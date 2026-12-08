import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/category.dart';
import 'package:pocket_quest/model/spending_limit.dart';
import 'package:pocket_quest/model/transaction.dart';
import 'package:pocket_quest/model/wallet.dart';
import 'package:pocket_quest/service/spending_limit_service.dart';
import 'package:pocket_quest/service/transaction_service.dart';

void main() {
  late SpendingLimitService service;
  late TransactionService transactionService;
  late Category food;
  late Wallet wallet;
  late SpendingLimit spendingLimit;

  setUp(() {
    transactionService = TransactionService();

    service = SpendingLimitService(transactionService: transactionService);

    food = Category(id: 1, name: 'Food');
    wallet = Wallet(name: 'My Wallet', balance: 200);

    spendingLimit = SpendingLimit(
      id: 1,
      name: 'Food Budget',
      limitAmount: 100,
      category: food,
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 30),
      status: SpendingLimitStatus.completed,
    );
  });

  group('Spending Limit Service', () {
    test('should create a spending limit', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      expect(service.viewAllSpendingLimits(), hasLength(1));
      expect(service.getLimitAmount(spendingLimitId: 1), 100);
    });

    test('should not create invalid spending limits', () {
      expect(
        () => service.createSpendingLimit(
          spendingLimit: SpendingLimit(
            id: 2,
            name: ' ',
            limitAmount: 100,
            category: food,
            startDate: DateTime(2026, 11, 1),
            endDate: DateTime(2026, 11, 30),
            status: SpendingLimitStatus.completed,
          ),
        ),
        throwsException,
      );
    });

    test('should update a spending limit', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      final updatedLimit = SpendingLimit(
        id: 1,
        name: 'Lunch Budget',
        limitAmount: 200,
        category: food,
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 30),
        status: SpendingLimitStatus.completed,
      );

      service.updateSpendingLimit(newSpendingLimit: updatedLimit);

      expect(service.getLimitAmount(spendingLimitId: 1), 200);
      expect(service.viewAllSpendingLimits().first.name, 'Lunch Budget');
    });

    test('should remove a spending limit', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      service.removeSpendingLimit(spendingLimitId: 1);

      expect(service.viewAllSpendingLimits(), isEmpty);
    });

    test('should calculate spent amount', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      transactionService.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          sourceWallet: wallet,
          createdAt: DateTime(2026, 11, 10),
        ),
      );
      service.getSpentAmount(spendingLimitId: 1);

      expect(service.getSpentAmount(spendingLimitId: 1), 30);
    });

    test('should calculate remaining amount', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      transactionService.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Lunch',
          amount: 30,
          transactionType: TransactionType.expense,
          category: food,
          sourceWallet: wallet,
          createdAt: DateTime(2026, 11, 10),
        ),
      );

      expect(
        spendingLimit.limitAmount - service.getSpentAmount(spendingLimitId: 1),
        70,
      );
    });

    test('should return overspending status', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      transactionService.addTransaction(
        transaction: Transaction(
          id: 1,
          name: 'Dinner',
          amount: 120,
          transactionType: TransactionType.expense,
          category: food,
          sourceWallet: wallet,
          createdAt: DateTime(2026, 11, 10),
        ),
      );

      service.getSpentAmount(spendingLimitId: 1);
      expect(spendingLimit.getStatus(), SpendingLimitStatus.overspending);
    });

    test('should return underspending status', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      expect(spendingLimit.getStatus(), SpendingLimitStatus.completed);
    });

    test('should return empty expenses when there are no transactions', () {
      service.createSpendingLimit(spendingLimit: spendingLimit);

      expect(service.getRecentExpenses(spendingLimitId: 1), isEmpty);
    });
  });
}
