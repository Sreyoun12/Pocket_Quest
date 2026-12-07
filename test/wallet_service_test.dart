
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/service/wallet_service.dart';

void main() {
  late WalletService service;

  setUp(() {
    service = WalletService();
  });

  group('Wallet Service', () {
    test('should create a wallet', () {
      service.createWallet(
        name: 'My Wallet',
        balance: 100,
        currency: 'USD',
      );

      final wallets = service.getAllWallets();

      expect(wallets, hasLength(1));
      expect(wallets.first.name, 'My Wallet');
      expect(wallets.first.balance, 100);
      expect(wallets.first.currency, 'USD');
    });

    test('should not create wallet with invalid information', () {
      expect(
        () => service.createWallet(
          name: ' ',
          balance: 100,
          currency: 'USD',
        ),
        throwsException,
      );

      expect(
        () => service.createWallet(
          name: 'Wallet',
          balance: -10,
          currency: 'USD',
        ),
        throwsException,
      );

      expect(
        () => service.createWallet(
          name: 'Wallet',
          balance: 100,
          currency: 'EUR',
        ),
        throwsException,
      );
    });

    test('should return current wallet balance', () {
      service.createWallet(
        name: 'My Wallet',
        balance: 100,
        currency: 'USD',
      );

      final wallet = service.getAllWallets().first;

      expect(service.getCurrentBalance(wallet), 100);
    });

    test('should calculate total balance by currency', () {
      service.createWallet(
        name: 'Wallet 1',
        balance: 100,
        currency: 'USD',
      );

      service.createWallet(
        name: 'Wallet 2',
        balance: 200,
        currency: 'USD',
      );

      service.createWallet(
        name: 'Wallet 3',
        balance: 5000,
        currency: 'KHR',
      );

      expect(service.getTotalUSDBalance(), 300);
      expect(service.getTotalKHRBalance(), 5000);
    });

    test('should return an empty wallet list initially', () {
      expect(service.getAllWallets(), isEmpty);
    });
  });
}
