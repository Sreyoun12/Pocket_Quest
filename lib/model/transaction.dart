import 'package:pocket_quest/model/saving_goal.dart';
import 'package:pocket_quest/model/wallet.dart';

import 'category.dart';

enum TransactionType { income, transfer, expense }

class Transaction {
  final int? id;
  String name;
  String? note;
  double amount;
  final TransactionType transactionType;
  Category? category;

  Wallet sourceWallet;
  Wallet? destinationWallet;
  SavingGoal? savingGoalDestination;

  final DateTime createdAt;
  DateTime updatedAt;

  Transaction({
    this.id,
    required this.name,
    this.note,
    required this.amount,
    required this.transactionType,
    this.category,
    required this.sourceWallet,
    this.savingGoalDestination,
    this.destinationWallet,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();
}
