import 'category.dart';

enum SpendingLimitStatus { inProgress, completed, overspending, underspending }

class SpendingLimit {
  final int? id;
  String name;
  double currentSpending;
  double limitAmount;
  Category category;
  DateTime startDate;
  DateTime endDate;
  SpendingLimitStatus status;

  final DateTime createdAt;
  DateTime updatedAt;

  SpendingLimit({
    this.id,
    required this.name,
    required this.limitAmount,
    this.currentSpending = 0,
    required this.category,
    required this.startDate,
    required this.endDate,
    this.status = SpendingLimitStatus.inProgress,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  double get remainingAmount => limitAmount - currentSpending;
  double get spendingPercentage => (currentSpending / limitAmount) * 100;

  // Get spending status
  SpendingLimitStatus getStatus() {
    // Period is still active
    if (DateTime.now().isBefore(endDate)) {
      return SpendingLimitStatus.inProgress;
    }

    // Period has ended
    if (currentSpending > limitAmount) {
      return SpendingLimitStatus.overspending;
    } else if (currentSpending == limitAmount) {
      return SpendingLimitStatus.completed;
    } else {
      return SpendingLimitStatus.underspending;
    }
  }
}
