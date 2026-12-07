import 'account.dart';
import 'currency.dart';

class Wallet extends Account {
  Wallet({
    super.id,
    required super.name,
    required super.balance,
    super.currency = Currency.usd,
  });
}
