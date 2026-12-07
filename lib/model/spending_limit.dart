import 'category.dart';
import 'currency.dart';

enum SpendingLimitStatus { completed, overspending, underspending }

class SpendingLimit {
  final int? id;
  String name;
  double limitAmount;
  Currency currency;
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
    this.currency = Currency.usd,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();
}
