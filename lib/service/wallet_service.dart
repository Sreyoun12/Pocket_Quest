import '../model/currency.dart';
import '../model/wallet.dart';

class WalletService {
  final List<Wallet> _wallets = [];

  // Get all wallets
  List<Wallet> getAllWallets() {
    return List.unmodifiable(_wallets);
  }

  void createWallet({
    required String name,
    required double balance,
    required Currency currency,
    int? id,
  }) {
    if (name.trim().isEmpty) {
      throw Exception('Wallet name cannot be empty!');
    }
    if (!balance.isFinite || balance < 0) {
      throw Exception('Wallet balance cannot be negative!');
    }
    if (id != null && _findWalletOrNull(id) != null) {
      throw Exception('Wallet already exists!');
    }

    int? walletId = id;
    walletId ??= _nextWalletId();

    _wallets.add(
      Wallet(
        id: walletId,
        name: name.trim(),
        balance: balance,
        currency: currency,
      ),
    );
  }

  // get current balance of each wallet
  double getCurrentBalance(Wallet wallet) {
    return wallet.balance;
  }

  double getTotalBalance([Currency currency = Currency.usd]) {
    double total = 0;
    for (Wallet wallet in _wallets) {
      if (wallet.currency == currency) {
        total += wallet.balance;
      }
    }
    return total;
  }

  Map<Currency, double> getTotalBalancesByCurrency() {
    return {
      Currency.usd: getTotalBalance(Currency.usd),
      Currency.khr: getTotalBalance(Currency.khr),
    };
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

  int _nextWalletId() {
    int nextId = 1;
    while (_findWalletOrNull(nextId) != null) {
      nextId++;
    }
    return nextId;
  }
}
