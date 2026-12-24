import 'package:flutter/material.dart';

import '../../../model/category.dart';
import '../../../model/transaction.dart';
import '../../../model/wallet.dart';
import '../../../service/transaction_service.dart';
import '../../widgets/app_navigation_bar.dart';
import 'wallet_transaction_widgets.dart';

class WalletHistoryScreen extends StatefulWidget {
  const WalletHistoryScreen({
    required this.wallet,
    required this.transactions,
    required this.onTabSelected,
    super.key,
  });

  final Wallet wallet;
  final TransactionService transactions;
  final ValueChanged<int> onTabSelected;

  @override
  State<WalletHistoryScreen> createState() => _WalletHistoryScreenState();
}

class _WalletHistoryScreenState extends State<WalletHistoryScreen> {
  TransactionType? _type;
  Category? _category;

  @override
  Widget build(BuildContext context) {
    final items = <Transaction>[];
    for (final transaction in walletTransactionsFor(
      widget.wallet,
      widget.transactions,
    )) {
      if (_type != null && transaction.transactionType != _type) continue;
      if (_category != null && transaction.category != _category) continue;
      items.add(transaction);
    }

    final categoryItems = <DropdownMenuItem<Category?>>[
      const DropdownMenuItem(value: null, child: Text('All categories')),
    ];
    for (final category in Category.values) {
      categoryItems.add(
        DropdownMenuItem(value: category, child: Text(category.label)),
      );
    }

    final transactionTiles = <Widget>[];
    for (final transaction in items) {
      transactionTiles.add(walletTransactionTile(transaction, widget.wallet));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Wrap(
              spacing: 6,
              children: [
                _filter('All', null),
                _filter('Income', TransactionType.income),
                _filter('Expense', TransactionType.expense),
                _filter('Transfer', TransactionType.transfer),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: DropdownButtonFormField<Category?>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categoryItems,
              onChanged: (value) => setState(() => _category = value),
            ),
          ),
          Expanded(
            child: transactionTiles.isEmpty
                ? const Center(child: Text('No matching transactions.'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: transactionTiles,
                  ),
          ),
        ],
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: 1,
        onDestinationSelected: _changeTab,
      ),
    );
  }

  Widget _filter(String label, TransactionType? type) => ChoiceChip(
    label: Text(label),
    selected: _type == type,
    onSelected: (_) => setState(() => _type = type),
  );

  void _changeTab(int index) {
    final onTabSelected = widget.onTabSelected;
    Navigator.of(context).popUntil((route) => route.isFirst);
    onTabSelected(index);
  }
}
