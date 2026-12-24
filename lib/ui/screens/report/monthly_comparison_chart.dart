import 'package:flutter/material.dart';

class MonthlyComparisonMonth {
  const MonthlyComparisonMonth({
    required this.label,
    required this.income,
    required this.expense,
  });

  final String label;
  final double income;
  final double expense;
}

class MonthlyComparisonChart extends StatelessWidget {
  const MonthlyComparisonChart({required this.months, super.key});

  final List<MonthlyComparisonMonth> months;

  @override
  Widget build(BuildContext context) {
    final maximum = _chartMaximum();
    final bars = <Widget>[];
    final labels = <Widget>[];

    for (final month in months) {
      bars.add(_monthBars(month, maximum));
      labels.add(
        Expanded(
          child: Text(
            month.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10),
          ),
        ),
      );
    }

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _legend(Color(0xFF62B693), 'Income'),
                const SizedBox(width: 12),
                _legend(Color(0xFFE78383), 'Expense'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  width: 36,
                  height: 192,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_axisLabel(maximum)),
                      Text(_axisLabel(maximum / 2)),
                      Text(_axisLabel(maximum / 4)),
                      const Text('0'),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 192,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: bars,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(children: labels),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _chartMaximum() {
    var largestAmount = 0.0;
    for (final month in months) {
      if (month.income > largestAmount) largestAmount = month.income;
      if (month.expense > largestAmount) largestAmount = month.expense;
    }
    if (largestAmount == 0) return 500;
    return (largestAmount / 500).ceil() * 500.0;
  }

  Widget _legend(Color color, String label) => Row(
    children: [
      Container(width: 10, height: 10, color: color),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );

  Widget _monthBars(MonthlyComparisonMonth month, double maximum) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _bar(month.income, maximum, const Color(0xFF62B693))),
          const SizedBox(width: 3),
          Expanded(
            child: _bar(month.expense, maximum, const Color(0xFFE78383)),
          ),
        ],
      ),
    ),
  );

  Widget _bar(double amount, double maximum, Color color) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      SizedBox(
        height: 18,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _compactAmount(amount),
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      const SizedBox(height: 2),
      Container(
        height: maximum == 0 ? 0 : amount / maximum * 160,
        color: color,
      ),
    ],
  );

  String _compactAmount(double amount) {
    if (amount >= 1000) return '\$${(amount / 1000).toStringAsFixed(1)}k';
    return '\$${amount.toStringAsFixed(0)}';
  }

  String _axisLabel(double amount) {
    if (amount >= 1000) {
      final thousands = amount / 1000;
      final decimals = thousands == thousands.round() ? 0 : 1;
      return '${thousands.toStringAsFixed(decimals)}k';
    }
    return amount.toStringAsFixed(0);
  }
}
