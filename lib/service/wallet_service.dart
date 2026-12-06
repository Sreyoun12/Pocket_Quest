import '../model/wallet.dart';

class WalletService {
  final Wallet _mainWallet = Wallet(
    name: 'My Wallet',
    balance: 0,
  );

  // Get wallet
  Wallet getWallet() {
    return _mainWallet;
  }

  // Update wallet name
  void updateWalletName({required String name}) {
    if (name.trim().isEmpty) {
      throw Exception('Wallet name cannot be empty!');
    }

    _mainWallet.name = name.trim();
  }

  // Get current balance
  double getCurrentBalance() {
    return _mainWallet.balance;
  }
}