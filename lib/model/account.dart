abstract class Account {
  final int? id;
  String name;
  double balance;
  String currency;

  Account({
    this.id,
    required this.name,
    this.balance = 0,
    this.currency = 'USD',
  });

  // Get currency symbol
  String get currencySymbol {
    if (currency == 'USD') return '\$';
    if (currency == 'KHR') return '៛';
    return currency;
  }

  // Get formatted balance
  String get formattedBalance {
    return currency == 'USD'
        ? '\$${balance.toStringAsFixed(2)}'
        : '${balance.toStringAsFixed(2)}$currencySymbol';
  }

  // Deposit money
  void deposit(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Invalid amount!');
    }
    balance += amount;
  }

  // Withdraw money
  void withdraw(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Invalid amount!');
    }
    if (balance < amount) {
      throw Exception('Insufficient balance!');
    }
    balance -= amount;
  }
}
