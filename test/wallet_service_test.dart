import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/currency.dart';
import 'package:pocket_quest/service/wallet_service.dart';

void main() {
  late WalletService service;

  setUp(() {
    service = WalletService();
  });

  group('view all Wallet', () {
    test('should return all wallets', () {
      final wallets = service.getAllWallets();

      expect(wallets, isEmpty);
    });
  });

  group('Create Wallet', () {
    test('should create a new wallet', () {
      service.createWallet(
        name: 'My Wallet',
        balance: 100,
        currency: Currency.usd,
      );

      final wallets = service.getAllWallets();
      expect(wallets.length, 1);
      expect(wallets[0].name, 'My Wallet');
      expect(wallets[0].balance, 100);
      expect(wallets[0].currency, Currency.usd);
    });
    test('should not create a wallet with an empty name', () {
      expect(
        () => service.createWallet(
          name: '',
          balance: 100,
          currency: Currency.usd,
        ),
        throwsException,
      );
    });
  });

  group('Get Current Balance of one wallet', () {
    test('should return the current wallet balance', () {
      service.createWallet(
        name: 'My Wallet',
        balance: 100,
        currency: Currency.usd,
      );
      final wallets = service.getAllWallets();
      final wallet = wallets[0];

      expect(service.getCurrentBalance(wallet), 100);
    });
  });

  group('Get Total Balance', () {
    test('should return the total balance of all wallets', () {
      service.createWallet(
        name: 'Wallet 1',
        balance: 100,
        currency: Currency.usd,
      );
      service.createWallet(
        name: 'Wallet 2',
        balance: 200,
        currency: Currency.usd,
      );

      expect(service.getTotalBalance(), 300);
    });
  });
}
