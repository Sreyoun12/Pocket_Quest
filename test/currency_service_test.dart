import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/currency.dart';
import 'package:pocket_quest/service/currency_service.dart';

void main() {
  group('Currency conversion', () {
    test('converts USD to KHR using the fixed rate', () {
      final service = CurrencyService();

      expect(
        service.convert(amount: 12.5, from: Currency.usd, to: Currency.khr),
        50000,
      );
    });

    test('converts KHR to USD using the inverse rate', () {
      final service = CurrencyService();

      expect(
        service.convert(amount: 4000, from: Currency.khr, to: Currency.usd),
        1,
      );
    });

    test('rounds USD to two decimal places', () {
      final service = CurrencyService();

      expect(
        service.convert(amount: 1234, from: Currency.khr, to: Currency.usd),
        0.31,
      );
    });

    test('rounds KHR to whole riel', () {
      final service = CurrencyService();

      expect(
        service.convert(amount: 1.234, from: Currency.usd, to: Currency.khr),
        4936,
      );
    });

    test('rejects invalid exchange rates', () {
      for (final rate in [0.0, -4000.0, double.nan, double.infinity]) {
        expect(
          () => CurrencyService(usdToKhrRate: rate).validateRate(),
          throwsException,
        );
      }
    });
  });
}
