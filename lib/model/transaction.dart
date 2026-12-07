import 'account.dart';
import 'category.dart';
import 'currency.dart';

enum TransactionType { income, transfer, expense }

class Transaction {
  final int? id;
  String name;
  double amount;
  double? convertedAmount;
  double? exchangeRate;
  final TransactionType transactionType;
  Category category;
  Account source;
  Account? destination;
  final DateTime createdAt;
  DateTime updatedAt;

  Transaction({
    this.id,
    required this.name,
    required this.amount,
    this.convertedAmount,
    this.exchangeRate,
    required this.transactionType,
    required this.category,
    required this.source,
    this.destination,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Currency get currency => source.currency;
}
