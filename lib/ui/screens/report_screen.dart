import 'package:flutter/material.dart';

import '../../model/saving_goal.dart';
import '../../model/transaction.dart';
import '../../service/saving_goal_service.dart';
import '../../service/transaction_service.dart';
import '../../service/wallet_service.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({
    required this.walletService,
    required this.transactionService,
    required this.savingGoalService,
    super.key,
  });

  final WalletService walletService;
  final TransactionService transactionService;
  final SavingGoalService savingGoalService;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final income = transactionService.getMonthlyIncome(now.month, now.year);
    final expenses = transactionService.getMonthlyExpense(now.month, now.year);
    final expensesByCategory = _expensesByCategory(now);
    final goals = savingGoalService.viewAllSavingGoal();
    final months = _lastSixMonths(now);
    var maxAmount = 0.0;
    for (final month in months) {
      if (month.income > maxAmount) maxAmount = month.income;
      if (month.expense > maxAmount) maxAmount = month.expense;
    }
    final axisMaximum = maxAmount == 0
        ? 500.0
        : (maxAmount / 500).ceil() * 500.0;

    final monthBars = <Widget>[];
    final monthLabels = <Widget>[];
    final monthTotals = <Widget>[];
    for (final month in months) {
      monthBars.add(_monthBars(month, axisMaximum));
      monthLabels.add(
        Expanded(
          child: Text(
            month.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10),
          ),
        ),
      );
      monthTotals.add(_monthTotals(month));
    }

    const categoryColors = [
      Color(0xFF176B58),
      Color(0xFF478F80),
      Color(0xFF89A95E),
      Color(0xFFCC9B56),
      Color(0xFF8A7AA8),
    ];
    final categoryRows = <Widget>[];
    var categoryIndex = 0;
    for (final entry in expensesByCategory.entries) {
      final percent = expenses == 0 ? 0.0 : entry.value / expenses;
      categoryRows.add(
        _categoryRow(
          entry.key,
          percent,
          categoryColors[categoryIndex % categoryColors.length],
        ),
      );
      categoryIndex++;
    }

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Report')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          const Text(
            'Financial Overview',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _summary(
                'Total Income',
                income,
                const Color(0xFF21866A),
              ),
              const SizedBox(width: 8),
              _summary(
                'Total Expense',
                expenses,
                const Color(0xFFD66A55),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Monthly Financial Comparison',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Card(
            color: const Color(0xFFE6E8E7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _legendDot(const Color(0xFF62B693), 'Income'),
                      const SizedBox(width: 12),
                      _legendDot(const Color(0xFFE78383), 'Expense'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 36,
                        height: 112,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(_axisLabel(axisMaximum)),
                            Text(_axisLabel(axisMaximum / 2)),
                            Text(_axisLabel(axisMaximum / 4)),
                            const Text('0'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          children: [
                            SizedBox(
                              height: 112,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: monthBars,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(children: monthLabels),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      const SizedBox(width: 34),
                      Expanded(
                        child: Text(
                          'Income',
                          style: TextStyle(
                            color: Color(0xFF21866A),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Expense',
                          style: TextStyle(
                            color: Color(0xFFD66A55),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ...monthTotals,
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Expense By category',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          if (expensesByCategory.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No expenses recorded this month.'),
            )
          else ...categoryRows,
          const SizedBox(height: 8),
          const Text(
            'Saving Goal Summarize',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              _goalCount(
                'Completed',
                GoalStatus.completed,
                goals.length,
              ),
              const SizedBox(width: 8),
              _goalCount(
                'Not completed',
                GoalStatus.notCompleted,
                goals.length,
              ),
            ],
          ),
          Text(
            'Total Wallet Balance: \$${_totalBalance().toStringAsFixed(2)}',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) => Row(
    children: [
      Container(width: 10, height: 10, color: color),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );

  Widget _summary(String title, double amount, Color color) => Expanded(
    child: Card(
      color: const Color(0xFFE6E8E7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: 92,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _goalCount(
    String title,
    GoalStatus status,
    int total,
  ) => Expanded(
    child: Card(
      color: const Color(0xFFE6E8E7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${savingGoalService.getGoalCountByStatus(status: status)} of $total',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            Text(title, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    ),
  );

  Widget _monthBars(_Month month, double maximum) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              height: maximum == 0 ? 0 : month.income / maximum * 100,
              color: const Color(0xFF62B693),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: Container(
              height: maximum == 0 ? 0 : month.expense / maximum * 100,
              color: const Color(0xFFE78383),
            ),
          ),
        ],
      ),
    ),
  );

  String _axisLabel(double amount) {
    if (amount >= 1000) {
      final thousands = amount / 1000;
      return '${thousands.toStringAsFixed(thousands == thousands.round() ? 0 : 1)}k';
    }
    return amount.toStringAsFixed(0);
  }

  Widget _monthTotals(_Month month) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            month.label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Text(
            '\$${month.income.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Color(0xFF21866A),
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: Text(
            '\$${month.expense.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Color(0xFFD66A55),
              fontSize: 11,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _categoryRow(String category, double percent, Color color) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$category ${(percent * 100).round()}%'),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 7,
            color: color,
            backgroundColor: const Color(0xFFD5D9D7),
          ),
        ),
      ],
    ),
  );

  List<_Month> _lastSixMonths(DateTime now) {
    return List.generate(6, (index) {
      final date = DateTime(now.year, now.month - 5 + index);
      return _Month(
        _monthName(date.month),
        transactionService.getMonthlyIncome(date.month, date.year),
        transactionService.getMonthlyExpense(date.month, date.year),
      );
    });
  }

  Map<String, double> _expensesByCategory(DateTime now) {
    final totals = <String, double>{};
    for (final transaction in transactionService.viewAllTransactions()) {
      if (transaction.transactionType != TransactionType.expense ||
          transaction.createdAt.month != now.month ||
          transaction.createdAt.year != now.year) {
        continue;
      }
      final category = transaction.category?.name ?? 'Other';
      totals.update(
        category,
        (total) => total + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    return totals;
  }

  double _totalBalance() => walletService.getAllWallets().fold<double>(
    0,
    (total, wallet) => total + wallet.currentBalance,
  );

  String _monthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }
}

class _Month {
  const _Month(this.label, this.income, this.expense);

  final String label;
  final double income;
  final double expense;
}
