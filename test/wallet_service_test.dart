import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/service/wallet_service.dart';

void main() {
  late WalletService service;

  setUp(() {
    service = WalletService();
  });

  group('Wallet Service', () {
    test('should create a wallet', () {
      service.createWallet(name: 'My Wallet', balance: 100);

      final wallets = service.getAllWallets();

      expect(wallets, hasLength(1));
      expect(wallets.first.name, 'My Wallet');
      expect(wallets.first.balance, 100);
    });

    test('should not create wallet with invalid information', () {
      expect(
        () => service.createWallet(name: ' ', balance: 100),
        throwsException,
      );

      expect(
        () => service.createWallet(name: 'Wallet', balance: -10),
        throwsException,
      );
    });

    test('should return current wallet balance', () {
      service.createWallet(name: 'My Wallet', balance: 100);

      final wallet = service.getAllWallets().first;

      expect(service.getCurrentBalance(wallet), 100);
    });

    test('should calculate total balance across wallets', () {
      service.createWallet(name: 'Wallet 1', balance: 100);

      service.createWallet(name: 'Wallet 2', balance: 200);

      service.createWallet(name: 'Wallet 3', balance: 5000);

      final wallets = service.getAllWallets();
      expect(
        wallets.fold<double>(0, (total, wallet) => total + wallet.balance),
        5300,
      );
    });

    test('should return an empty wallet list initially', () {
      expect(service.getAllWallets(), isEmpty);
    });
  });
}
