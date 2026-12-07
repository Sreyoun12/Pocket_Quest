import 'currency.dart';

abstract class Account {
  final int? id;
  String name;
  double balance;
  Currency currency;

  Account({
    required this.id,
    required this.name,
    this.balance = 0,
    this.currency = Currency.usd,
  });

  void deposit(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Amount is invalid!');
    }
    balance += amount;
  }

  void withdraw(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Amount is invalid!');
    }
    if (balance < amount) {
      throw Exception('Balance is insufficient!');
    }
    balance -= amount;
  }
}
