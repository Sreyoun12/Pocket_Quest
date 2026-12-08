import 'package:pocket_quest/model/saving_goal.dart';

import 'account.dart';
import 'category.dart';

enum TransactionType { income, transfer, expense }

class Transaction {
  final int? id;
  String name;
  double amount;
  final TransactionType transactionType;
  Category? category;

  Account sourceWallet;
  Account? destinationWallet;
  SavingGoal? savingGoalDestination;

  final DateTime createdAt;
  DateTime updatedAt;

  Transaction({
    this.id,
    required this.name,
    required this.amount,
    required this.transactionType,
    this.category,
    required this.sourceWallet,
    this.destinationWallet,
    this.savingGoalDestination,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();
}
