import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/service/wallet_service.dart';

void main() {
  late WalletService service;

  setUp(() {
    service = WalletService();
  });

  group('Get Wallet', () {
    test('should return the main wallet', () {
      final wallet = service.getWallet();

      expect(wallet.name, 'My Wallet');
      expect(wallet.balance, 0);
    });
  });

  group('Update Wallet Name', () {
    test('should update wallet name', () {
      service.updateWalletName(name: 'My New Wallet');

      expect(service.getWallet().name, 'My New Wallet');
    });

    test('should not update with an empty name', () {
      expect(
        () => service.updateWalletName(name: ''),
        throwsException,
      );
    });

    test('should not update with a name containing only spaces', () {
      expect(
        () => service.updateWalletName(name: '   '),
        throwsException,
      );
    });
  });

  group('Get Current Balance', () {
    test('should return the current wallet balance', () {
      final wallet = service.getWallet();

      wallet.deposit(100);

      expect(service.getCurrentBalance(), 100);
    });
  });
}