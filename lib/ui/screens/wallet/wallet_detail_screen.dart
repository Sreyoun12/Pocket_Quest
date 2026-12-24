import 'package:flutter/material.dart';

import '../../../model/category.dart';
import '../../../model/transaction.dart';
import '../../../model/wallet.dart';
import '../../../service/transaction_service.dart';
import '../../widgets/app_navigation_bar.dart';
import '../../widgets/simple_input_dialog.dart';
import '../../widgets/show_error_message.dart';
import 'wallet_history_screen.dart';
import 'wallet_transaction_widgets.dart';

class WalletDetailScreen extends StatefulWidget {
  const WalletDetailScreen({
    required this.wallet,
    required this.transactionService,
    required this.onTabSelected,
    required this.onChanged,
    super.key,
  });

  final Wallet wallet;
  final TransactionService transactionService;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onChanged;

  @override
  State<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends State<WalletDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final transactions = walletTransactionsFor(
      widget.wallet,
      widget.transactionService,
    );
    final recentTransactions = <Widget>[];
    for (var index = 0; index < transactions.length && index < 5; index++) {
      recentTransactions.add(
        walletTransactionTile(transactions[index], widget.wallet),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.wallet.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 54,
                  color: const Color(0xFFE6E8E7),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.wallet.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _balance('Current', widget.wallet.currentBalance),
              const SizedBox(width: 8),
              _balance('Virtual', widget.wallet.virtualBalance),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _addTransaction(TransactionType.income),
                  icon: const Icon(Icons.south_west_rounded),
                  label: const Text('Income'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _addTransaction(TransactionType.expense),
                  icon: const Icon(Icons.north_east_rounded),
                  label: const Text('Expense'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent History',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(onPressed: _openHistory, child: const Text('See all')),
            ],
          ),
          if (recentTransactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No transactions for this wallet yet.'),
            ),
          ...recentTransactions,
        ],
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: 1,
        onDestinationSelected: _changeTab,
      ),
    );
  }

  Widget _balance(String title, double amount) => Expanded(
    child: Card(
      color: const Color(0xFFE6E8E7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );

  void _openHistory() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => WalletHistoryScreen(
          wallet: widget.wallet,
          transactions: widget.transactionService,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
  }

  void _changeTab(int index) {
    final onTabSelected = widget.onTabSelected;
    Navigator.of(context).popUntil((route) => route.isFirst);
    onTabSelected(index);
  }

  Future<void> _addTransaction(TransactionType type) async {
    final input = await showSimpleInputDialog(
      context,
      title: type == TransactionType.income ? 'Add income' : 'Add expense',
      nameLabel: 'Name',
      amountLabel: 'Amount',
      noteLabel: 'Note (optional)',
      categories: Category.values,
      defaultCategory: type == TransactionType.income
          ? Category.salary
          : Category.other,
    );
    if (input == null || !mounted) return;

    try {
      widget.transactionService.addTransaction(
        transaction: Transaction(
          id: widget.transactionService.transactions.length + 1,
          name: input.name,
          note: input.note,
          amount: input.amount,
          transactionType: type,
          category: input.category,
          sourceWallet: widget.wallet,
        ),
      );
      setState(() {});
      widget.onChanged();
    } on Exception catch (error) {
      showErrorMessage(context, error);
    }
  }
}
