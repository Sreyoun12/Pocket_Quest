abstract class Account {
  final int? id;
  String name;
  double balance;

  Account({this.id, required this.name, this.balance = 0});

  // Deposit money
  void deposit(double amount) {
    if (amount <= 0) {
      throw Exception('Invalid amount!');
    }
    balance += amount;
  }

  // Withdraw money
  void withdraw(double amount) {
    if (amount <= 0) {
      throw Exception('Invalid amount!');
    }
    if (balance < amount) {
      throw Exception('Insufficient balance!');
    }
    balance -= amount;
  }
}
