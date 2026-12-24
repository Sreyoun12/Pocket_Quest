import 'package:flutter/material.dart';

import '../../../model/saving_goal.dart';
import '../../../model/transaction.dart';
import '../../../service/saving_goal_service.dart';
import '../../../service/transaction_service.dart';
import 'monthly_comparison_chart.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({
    required this.transactionService,
    required this.savingGoalService,
    super.key,
  });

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
              _summary('Total Income', income, const Color(0xFF21866A)),
              const SizedBox(width: 8),
              _summary('Total Expense', expenses, const Color(0xFFD66A55)),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Monthly Financial Comparison',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          MonthlyComparisonChart(months: months),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Expense By category',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                if (expensesByCategory.isEmpty)
                  const Text('No expenses recorded this month.')
                else
                  ...categoryRows,
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Saving Goal Summarize',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              _goalCount('Completed', GoalStatus.completed, goals.length),
              const SizedBox(width: 8),
              _goalCount(
                'Not completed',
                GoalStatus.notCompleted,
                goals.length,
              ),
            ],
          ),
        ],
      ),
    );
  }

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

  Widget _goalCount(String title, GoalStatus status, int total) => Expanded(
    child: Card(
      color: Colors.white,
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

  List<MonthlyComparisonMonth> _lastSixMonths(DateTime now) {
    final months = <MonthlyComparisonMonth>[];
    for (var index = 0; index < 6; index++) {
      final date = DateTime(now.year, now.month - 5 + index);
      months.add(
        MonthlyComparisonMonth(
          label: _monthName(date.month),
          income: transactionService.getMonthlyIncome(date.month, date.year),
          expense: transactionService.getMonthlyExpense(date.month, date.year),
        ),
      );
    }
    return months;
  }

  Map<String, double> _expensesByCategory(DateTime now) {
    final totals = <String, double>{};
    for (final transaction in transactionService.viewAllTransactions()) {
      if (transaction.transactionType != TransactionType.expense ||
          transaction.createdAt.month != now.month ||
          transaction.createdAt.year != now.year) {
        continue;
      }
      final category = transaction.category?.label ?? 'Other';
      totals.update(
        category,
        (total) => total + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    return totals;
  }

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
