import '../model/spending_limit.dart';
import '../model/transaction.dart';
import 'transaction_service.dart';

class SpendingLimitService {
  final List<SpendingLimit> spendingLimits = [];
  final TransactionService transactionService;

  SpendingLimitService({TransactionService? transactionService})
    : transactionService = transactionService ?? TransactionService();

  List<Transaction> get transactions => transactionService.transactions;

  // Create spending limit
  void createSpendingLimit({required SpendingLimit spendingLimit}) {
    if (spendingLimit.id != null &&
        _findSpendingLimitOrNull(spendingLimit.id) != null) {
      throw Exception('Spending limit already exists!');
    }

    if (spendingLimit.name.trim().isEmpty) {
      throw Exception('Spending limit name cannot be empty!');
    }

    if (!spendingLimit.limitAmount.isFinite || spendingLimit.limitAmount <= 0) {
      throw Exception('Limit amount must be greater than zero!');
    }

    if (!spendingLimit.endDate.isAfter(spendingLimit.startDate)) {
      throw Exception('End date must be after start date!');
    }

    spendingLimit.name = spendingLimit.name.trim();
    spendingLimits.add(spendingLimit);
  }

  // Remove spending limit
  void removeSpendingLimit({required int spendingLimitId}) {
    SpendingLimit? spendingLimit = _findSpendingLimitOrNull(spendingLimitId);

    if (spendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    spendingLimits.remove(spendingLimit);
  }

  // Update spending limit
  void updateSpendingLimit({required SpendingLimit newSpendingLimit}) {
    SpendingLimit? oldSpendingLimit = _findSpendingLimitOrNull(
      newSpendingLimit.id,
    );

    if (oldSpendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    if (newSpendingLimit.name.trim().isEmpty) {
      throw Exception('Spending limit name cannot be empty!');
    }

    if (!newSpendingLimit.limitAmount.isFinite ||
        newSpendingLimit.limitAmount <= 0) {
      throw Exception('Limit amount must be greater than zero!');
    }

    if (!newSpendingLimit.endDate.isAfter(newSpendingLimit.startDate)) {
      throw Exception('Invalid spending limit dates!');
    }

    oldSpendingLimit.name = newSpendingLimit.name.trim();
    oldSpendingLimit.limitAmount = newSpendingLimit.limitAmount;
    oldSpendingLimit.category = newSpendingLimit.category;
    oldSpendingLimit.startDate = newSpendingLimit.startDate;
    oldSpendingLimit.endDate = newSpendingLimit.endDate;
    oldSpendingLimit.updatedAt = DateTime.now();

    // Status is calculated by getStatus()
  }

  // View all spending limits
  List<SpendingLimit> viewAllSpendingLimits() {
    return List.unmodifiable(spendingLimits);
  }

  // Get spending limit period
  Duration getSpendingLimitPeriod({required int spendingLimitId}) {
    SpendingLimit? spendingLimit = _findSpendingLimitOrNull(spendingLimitId);

    if (spendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    return spendingLimit.endDate.difference(spendingLimit.startDate);
  }

  // Get limit amount
  double getLimitAmount({required int spendingLimitId}) {
    SpendingLimit? spendingLimit = _findSpendingLimitOrNull(spendingLimitId);

    if (spendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    return spendingLimit.limitAmount;
  }

  // Calculate total spending
  double getSpentAmount({required int spendingLimitId}) {
    SpendingLimit? spendingLimit = _findSpendingLimitOrNull(spendingLimitId);

    if (spendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    double total = 0;

    for (Transaction transaction in transactionService.viewAllTransactions()) {
      if (transaction.transactionType == TransactionType.expense &&
          transaction.source.currency == spendingLimit.currency &&
          transaction.category.id == spendingLimit.category.id &&
          _isWithinDateRange(
            transaction.createdAt,
            spendingLimit.startDate,
            spendingLimit.endDate,
          )) {
        total += transaction.amount;
      }
    }

    return total;
  }

  // Calculate remaining budget
  double getRemainingAmount({required int spendingLimitId}) {
    SpendingLimit? spendingLimit = _findSpendingLimitOrNull(spendingLimitId);

    if (spendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    double spent = getSpentAmount(spendingLimitId: spendingLimitId);

    return spendingLimit.limitAmount - spent;
  }

  // Get spending limit status
  SpendingLimitStatus getStatus({required int spendingLimitId}) {
    SpendingLimit? spendingLimit = _findSpendingLimitOrNull(spendingLimitId);

    if (spendingLimit == null) {
      throw Exception('Spending limit not found!');
    }

    double spent = getSpentAmount(spendingLimitId: spendingLimitId);

    if (spent > spendingLimit.limitAmount) {
      spendingLimit.status = SpendingLimitStatus.overspending;
    } else if (spent == spendingLimit.limitAmount) {
      spendingLimit.status = SpendingLimitStatus.completed;
    } else {
      spendingLimit.status = SpendingLimitStatus.underspending;
    }

    return spendingLimit.status;
  }

  // Check whether a transaction date is within the spending period
  bool _isWithinDateRange(
    DateTime transactionDate,
    DateTime startDate,
    DateTime endDate,
  ) {
    DateTime transactionDay = DateTime(
      transactionDate.year,
      transactionDate.month,
      transactionDate.day,
    );

    DateTime startDay = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    DateTime endDay = DateTime(endDate.year, endDate.month, endDate.day);

    return !transactionDay.isBefore(startDay) &&
        !transactionDay.isAfter(endDay);
  }

  // Helper: Find spending limit
  SpendingLimit? _findSpendingLimitOrNull(int? spendingLimitId) {
    for (SpendingLimit spendingLimit in spendingLimits) {
      if (spendingLimit.id == spendingLimitId) {
        return spendingLimit;
      }
    }

    return null;
  }
}
