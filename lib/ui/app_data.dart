import '../model/saving_goal.dart';
import '../model/category.dart';
import '../model/transaction.dart';
import '../service/saving_goal_service.dart';
import '../service/transaction_service.dart';
import '../service/wallet_service.dart';

class AppData {
  final walletService = WalletService();
  final transactionService = TransactionService();
  late final savingGoalService = SavingGoalService(
    transactionService: transactionService,
  );

  AppData() {
    walletService.createWallet(name: 'Cash', balance: 300);
    walletService.createWallet(name: 'ABA Bank', balance: 1130);

    final bank = walletService.getAllWallets()[1];
    final now = DateTime.now();
    const monthlyIncome = [1900.0, 1900.0, 1200.0, 1900.0, 1300.0, 1900.0];
    const monthlyExpenses = [1800.0, 1750.0, 1100.0, 1700.0, 1300.0, 1800.0];

    var transactionId = 1;
    for (var index = 0; index < monthlyIncome.length; index++) {
      final date = DateTime(now.year, now.month - 5 + index, 1);
      transactionService.addTransaction(
        transaction: Transaction(
          id: transactionId++,
          name: 'Monthly salary',
          amount: monthlyIncome[index],
          transactionType: TransactionType.income,
          category: Category.salary,
          sourceWallet: bank,
          createdAt: date,
        ),
      );
    }

    for (var index = 0; index < monthlyExpenses.length; index++) {
      final date = DateTime(now.year, now.month - 5 + index, 10);
      final total = monthlyExpenses[index];
      final amounts = [
        (total * 0.4).toStringAsFixed(2),
        (total * 0.3).toStringAsFixed(2),
        (total * 0.2).toStringAsFixed(2),
      ].map(double.parse).toList();
      amounts.add(
        total - amounts.fold<double>(0, (sum, amount) => sum + amount),
      );
      const expenseCategories = [
        Category.food,
        Category.shopping,
        Category.transportation,
        Category.other,
      ];

      for (
        var categoryIndex = 0;
        categoryIndex < expenseCategories.length;
        categoryIndex++
      ) {
        transactionService.addTransaction(
          transaction: Transaction(
            id: transactionId++,
            name: expenseCategories[categoryIndex].label,
            amount: amounts[categoryIndex],
            transactionType: TransactionType.expense,
            category: expenseCategories[categoryIndex],
            sourceWallet: bank,
            createdAt: date.add(Duration(minutes: categoryIndex)),
          ),
        );
      }
    }

    savingGoalService.createSavingGoal(
      goal: SavingGoal(
        id: 1,
        name: 'New Laptop',
        note: 'A laptop for school and projects.',
        targetAmount: 500,
      ),
    );
    savingGoalService.createSavingGoal(
      goal: SavingGoal(
        id: 2,
        name: 'New Phone',
        note: 'Saving for a phone upgrade.',
        targetAmount: 500,
      ),
    );
    savingGoalService.addMoney(goalId: 1, amount: 500, source: bank);
    savingGoalService.completeGoal(goalId: 1);
    savingGoalService.addMoney(goalId: 2, amount: 250, source: bank);
  }
}
