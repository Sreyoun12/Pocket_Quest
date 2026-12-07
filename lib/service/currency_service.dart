import '../model/currency.dart';

class CurrencyService {
  double usdToKhrRate;

  CurrencyService({this.usdToKhrRate = 4000});

  void validateRate() {
    if (!usdToKhrRate.isFinite || usdToKhrRate <= 0) {
      throw Exception('Exchange rate must be greater than zero!');
    }
  }

  double convert({
    required double amount,
    required Currency from,
    required Currency to,
  }) {
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Amount must be greater than zero!');
    }
    validateRate();

    if (from == to) {
      return _roundAmount(amount: amount, currency: to);
    }

    if (from == Currency.usd && to == Currency.khr) {
      return _roundAmount(
        amount: amount * usdToKhrRate,
        currency: Currency.khr,
      );
    }

    if (from == Currency.khr && to == Currency.usd) {
      return _roundAmount(
        amount: amount / usdToKhrRate,
        currency: Currency.usd,
      );
    }

    throw Exception('Unsupported currency conversion!');
  }

  double getExchangeRate({required Currency from, required Currency to}) {
    validateRate();
    if (from == to) {
      return 1;
    }
    if (from == Currency.usd && to == Currency.khr) {
      return usdToKhrRate;
    }
    if (from == Currency.khr && to == Currency.usd) {
      return 1 / usdToKhrRate;
    }
    throw Exception('Unsupported currency conversion!');
  }

  double _roundAmount({required double amount, required Currency currency}) {
    if (currency == Currency.usd) {
      return (amount * 100).roundToDouble() / 100;
    }
    return amount.roundToDouble();
  }
}
