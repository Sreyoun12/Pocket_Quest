import '../model/spending_limit.dart';
import '../model/transaction.dart';
import 'transaction_service.dart';

class SpendingLimitService {
  final List<SpendingLimit> spendingLimits = [];
  final TransactionService transactionService;

  SpendingLimitService({required this.transactionService});

  // Create spending limit
  void createSpendingLimit({required SpendingLimit spendingLimit}) {
    if (spendingLimit.id != null &&
        _findSpendingLimitOrNull(spendingLimit.id) != null) {
      throw Exception('Spending limit already exists!');
    }

    if (spendingLimit.name.trim().isEmpty ||
        !spendingLimit.limitAmount.isFinite ||
        spendingLimit.limitAmount <= 0 ||
        !spendingLimit.endDate.isAfter(spendingLimit.startDate)) {
      throw Exception('Invalid spending limit information!');
    }

    spendingLimits.add(spendingLimit);
  }

  // Update spending limit
  void updateSpendingLimit({required SpendingLimit newSpendingLimit}) {
    SpendingLimit? oldLimit =
        _findSpendingLimitOrNull(newSpendingLimit.id);

    if (oldLimit == null) {
      throw Exception('Spending limit not found!');
    }

    if (newSpendingLimit.name.trim().isEmpty ||
        !newSpendingLimit.limitAmount.isFinite ||
        newSpendingLimit.limitAmount <= 0 ||
        !newSpendingLimit.endDate.isAfter(newSpendingLimit.startDate)) {
      throw Exception('Invalid spending limit information!');
    }

    oldLimit.name = newSpendingLimit.name.trim();
    oldLimit.limitAmount = newSpendingLimit.limitAmount;
    oldLimit.category = newSpendingLimit.category;
    oldLimit.startDate = newSpendingLimit.startDate;
    oldLimit.endDate = newSpendingLimit.endDate;
    oldLimit.updatedAt = DateTime.now();
  }

  // Delete spending limit
  void removeSpendingLimit({required int spendingLimitId}) {
    SpendingLimit? limit = _findSpendingLimitOrNull(spendingLimitId);

    if (limit == null) {
      throw Exception('Spending limit not found!');
    }

    spendingLimits.remove(limit);
  }

  // View all spending limits
  List<SpendingLimit> viewAllSpendingLimits() {
    return List.unmodifiable(spendingLimits);
  }

  // Get limit amount
  double getLimitAmount({required int spendingLimitId}) {
    SpendingLimit? limit = _findSpendingLimitOrNull(spendingLimitId);

    if (limit == null) {
      throw Exception('Spending limit not found!');
    }

    return limit.limitAmount;
  }

  // Calculate total spending
  double getSpentAmount({required int spendingLimitId}) {
    SpendingLimit? limit = _findSpendingLimitOrNull(spendingLimitId);

    if (limit == null) {
      throw Exception('Spending limit not found!');
    }

    double total = 0;

    for (Transaction t in transactionService.transactions) {
      if (t.transactionType == TransactionType.expense &&
          t.category.name.toLowerCase() ==
              limit.category.name.toLowerCase() &&
          _isWithinDateRange(t.createdAt, limit.startDate, limit.endDate)) {
        total += t.amount;
      }
    }

    return total;
  }

  // Calculate remaining money
  double getRemainingAmount({required int spendingLimitId}) {
    return getLimitAmount(spendingLimitId: spendingLimitId) -
        getSpentAmount(spendingLimitId: spendingLimitId);
  }

  // Calculate spending percentage
  double getSpendingPercentage({required int spendingLimitId}) {
    double spent = getSpentAmount(spendingLimitId: spendingLimitId);
    double limit = getLimitAmount(spendingLimitId: spendingLimitId);

    return spent / limit * 100;
  }

  // Get spending status
  SpendingLimitStatus getStatus({required int spendingLimitId}) {
    SpendingLimit? limit = _findSpendingLimitOrNull(spendingLimitId);

    if (limit == null) {
      throw Exception('Spending limit not found!');
    }

    double spent = getSpentAmount(spendingLimitId: spendingLimitId);

    if (spent > limit.limitAmount) {
      limit.status = SpendingLimitStatus.overspending;
    } else if (spent == limit.limitAmount) {
      limit.status = SpendingLimitStatus.completed;
    } else {
      limit.status = SpendingLimitStatus.underspending;
    }

    return limit.status;
  }

  // Get recent expenses
  List<Transaction> getRecentExpenses({required int spendingLimitId}) {
    SpendingLimit? limit = _findSpendingLimitOrNull(spendingLimitId);

    if (limit == null) {
      throw Exception('Spending limit not found!');
    }

    List<Transaction> expenses =
        transactionService.transactions.where((t) {
      return t.transactionType == TransactionType.expense &&
          t.category.name.toLowerCase() ==
              limit.category.name.toLowerCase() &&
          _isWithinDateRange(t.createdAt, limit.startDate, limit.endDate);
    }).toList();

    expenses.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return expenses;
  }

  // Check date range
  bool _isWithinDateRange(
    DateTime date,
    DateTime startDate,
    DateTime endDate,
  ) {
    DateTime day = DateTime(date.year, date.month, date.day);
    DateTime start = DateTime(startDate.year, startDate.month, startDate.day);
    DateTime end = DateTime(endDate.year, endDate.month, endDate.day);

    return !day.isBefore(start) && !day.isAfter(end);
  }

  // Find spending limit
  SpendingLimit? _findSpendingLimitOrNull(int? spendingLimitId) {
    for (SpendingLimit limit in spendingLimits) {
      if (limit.id == spendingLimitId) {
        return limit;
      }
    }

    return null;
  }
}
