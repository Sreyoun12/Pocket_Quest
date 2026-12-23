class Wallet {
  int? id;
  String name;
  double _currentBalance; //store real balance
  double _virtualBalance; //store virtual balance after transfer to saving goal

  Wallet({
    this.id,
    required this.name,
    required this._currentBalance,
    required this._virtualBalance,
  }) {
    if (!_currentBalance.isFinite ||
        !_virtualBalance.isFinite ||
        _currentBalance < 0 ||
        _virtualBalance < 0 ||
        _virtualBalance > _currentBalance) {
      throw Exception('Invalid wallet balance!');
    }
  }

  void deposit(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Deposit amount must be greater than zero.');
    }
    _currentBalance += amount;
    _virtualBalance += amount;
  }

  double get currentBalance => _currentBalance;
  double get virtualBalance => _virtualBalance;

  void withdraw(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Withdrawal amount must be greater than zero.');
    }
    if (amount > _currentBalance) {
      throw Exception('Insufficient balance for withdrawal.');
    }
    if (amount > _virtualBalance) {
      throw Exception('Insufficient unallocated balance for withdrawal.');
    }
    _currentBalance -= amount;
    _virtualBalance -= amount;
  }

  void withdrawFromVirtual(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Withdrawal amount must be greater than zero.');
    }
    if (amount > _virtualBalance) {
      throw Exception('Insufficient virtual balance for withdrawal.');
    }
    _virtualBalance -= amount;
  }

  // Spend money that was already set aside for a saving goal.
  void spendReserved(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Withdrawal amount must be greater than zero.');
    }
    if (amount > _currentBalance || amount > _currentBalance - _virtualBalance) {
      throw Exception('Insufficient reserved balance for withdrawal.');
    }
    _currentBalance -= amount;
  }

  void depositToVirtual(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Virtual deposit amount must be greater than zero.');
    }
    if (_virtualBalance + amount > _currentBalance) {
      throw Exception('Virtual balance cannot exceed real balance.');
    }
    _virtualBalance += amount;
  }
}
