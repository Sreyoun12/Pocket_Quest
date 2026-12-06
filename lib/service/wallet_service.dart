import '../model/wallet.dart';

class WalletService {
  List<Wallet> _wallets = [];

  // Get all wallets
  List<Wallet> getAllWallets() {
    return List.unmodifiable(_wallets);
  }

  //create new wallet
  void createWallet({
    required String name,
    required double balance,
    required String currency,
  }) {
    Wallet? existingWallet = _findWalletOrNull(1);
    if (existingWallet != null) {
      throw Exception('Wallet already exists!');
    }
    if (name.trim().isEmpty) {
      throw Exception('Wallet name cannot be empty!');
    }
    if (balance < 0) {
      throw Exception('Wallet balance cannot be negative!');
    }
    if (currency.trim().isEmpty) {
      throw Exception('Wallet currency cannot be empty!');
    }

    _wallets.add(
      Wallet(name: name.trim(), balance: balance, currency: currency.trim()),
    );
  }

  // get current balance of each wallet
  double getCurrentBalance(Wallet wallet) {
    return wallet.balance;
  }

  // Get total balance
  double getTotalBalance() {
    double totalBalance = 0;
    for (Wallet wallet in _wallets) {
      totalBalance += wallet.balance;
    }
    return totalBalance;
  }

  //helpers
  Wallet? _findWalletOrNull(int? walletId) {
    for (Wallet wallet in _wallets) {
      if (wallet.id == walletId) {
        return wallet;
      }
    }
    return null;
  }
}
