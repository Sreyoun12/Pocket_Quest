enum Currency {
  usd(code: 'USD', name: 'US Dollar', symbol: '\$', decimalPlaces: 2),
  khr(code: 'KHR', name: 'Cambodian Riel', symbol: '៛', decimalPlaces: 0);

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimalPlaces,
  });

  final String code;
  final String name;
  final String symbol;
  final int decimalPlaces;
}
