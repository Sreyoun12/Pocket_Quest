import 'account.dart';

class Wallet extends Account {
  Wallet({
    super.id = 1,
    required super.name,
    required super.balance,
    required super.currency,
  });
}
