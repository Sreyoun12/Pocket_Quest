import '../model/wallet.dart';

class WalletService {
  final List<Wallet> _wallets = [];
  int _nextId = 1;

  // Get all wallets
  List<Wallet> getAllWallets() {
    return List.unmodifiable(_wallets);
  }

  // Create wallet
  void createWallet({
    required String name,
    required double balance,
    required String currency,
  }) {
    if (name.trim().isEmpty) {
      throw Exception('Wallet name cannot be empty!');
    }

    if (!balance.isFinite || balance < 0) {
      throw Exception('Invalid wallet balance!');
    }

    String selectedCurrency = currency.trim().toUpperCase();

    if (selectedCurrency != 'USD' &&
        selectedCurrency != 'KHR') {
      throw Exception('Unsupported currency!');
    }

    _wallets.add(
      Wallet(
        id: _nextId,
        name: name.trim(),
        balance: balance,
        currency: selectedCurrency,
      ),
    );
    _nextId++;
  }

  // Get current balance
  double getCurrentBalance(Wallet wallet) {
    return wallet.balance;
  }

  // Get total USD balance
  double getTotalUSDBalance() {
    double total = 0;

    for (Wallet wallet in _wallets) {
      if (wallet.currency == 'USD') {
        total += wallet.balance;
      }
    }

    return total;
  }

  // Get total KHR balance
  double getTotalKHRBalance() {
    double total = 0;

    for (Wallet wallet in _wallets) {
      if (wallet.currency == 'KHR') {
        total += wallet.balance;
      }
    }
    return total;
  }
}
