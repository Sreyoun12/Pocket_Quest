import '../model/wallet.dart';

class WalletService {
  final List<Wallet> _wallets = [];
  int _nextId = 1;

  // Get all wallets
  List<Wallet> getAllWallets() {
    return List.unmodifiable(_wallets);
  }

  // Create wallet
  void createWallet({required String name, required double balance}) {
    if (name.trim().isEmpty) {
      throw Exception('Wallet name cannot be empty!');
    }

    if (!balance.isFinite || balance < 0) {
      throw Exception('Invalid wallet balance!');
    }

    _wallets.add(Wallet(id: _nextId, name: name.trim(), balance: balance));
    _nextId++;
  }

  // Get current balance
  double getCurrentBalance(Wallet wallet) {
    return wallet.balance;
  }
}
