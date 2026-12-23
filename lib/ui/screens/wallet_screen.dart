import 'package:flutter/material.dart';

import '../../model/transaction.dart';
import '../../model/wallet.dart';
import '../../service/category_service.dart';
import '../../service/transaction_service.dart';
import '../../service/wallet_service.dart';
import '../widgets/app_navigation_bar.dart';
import '../widgets/simple_input_dialog.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({
    required this.walletService,
    required this.transactionService,
    required this.categoryService,
    required this.onChanged,
    required this.onTabSelected,
    super.key,
  });

  final WalletService walletService;
  final TransactionService transactionService;
  final CategoryService categoryService;
  final VoidCallback onChanged;
  final ValueChanged<int> onTabSelected;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final wallets = widget.walletService.getAllWallets();
    var total = 0.0;
    final walletCards = <Widget>[];

    for (final wallet in wallets) {
      total += wallet.currentBalance;
      walletCards.add(_walletCard(wallet));
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('My Wallets'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE6E8E7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total (all wallets)',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 58,
                  height: 50,
                  color: Colors.white,
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Wallets', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (wallets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Text('Create a wallet to see it here.'),
            ),
          ...walletCards,
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: _createWallet,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Create new Wallet'),
        ),
      ),
    );
  }

  Widget _walletCard(Wallet wallet) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => _WalletDetailScreen(
            wallet: wallet,
            transactionService: widget.transactionService,
            categoryService: widget.categoryService,
            onTabSelected: widget.onTabSelected,
            onChanged: () {
              setState(() {});
              widget.onChanged();
            },
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE6E8E7),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                wallet.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '\$${wallet.currentBalance.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(width: 8),
            Container(width: 1, height: 24, color: const Color(0xFFB8C0BC)),
            const SizedBox(width: 8),
            Text(
              '\$${wallet.virtualBalance.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
  void _createWallet() async {
    final input = await showSimpleInputDialog(
      context,
      title: 'Create wallet',
      nameLabel: 'Wallet name',
      amountLabel: 'Starting balance',
      allowZero: true,
    );
    if (input == null || !mounted) return;

    try {
      widget.walletService.createWallet(
        name: input.name,
        balance: input.amount,
      );
      setState(() {});
      widget.onChanged();
    } on Exception catch (error) {
      _showMessage(context, error);
    }
  }
}

class _WalletDetailScreen extends StatefulWidget {
  const _WalletDetailScreen({
    required this.wallet,
    required this.transactionService,
    required this.categoryService,
    required this.onTabSelected,
    required this.onChanged,
  });

  final Wallet wallet;
  final TransactionService transactionService;
  final CategoryService categoryService;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onChanged;

  @override
  State<_WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends State<_WalletDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final transactions = _walletTransactions(
      widget.wallet,
      widget.transactionService,
    );
    final recentTransactions = <Widget>[];

    for (var index = 0; index < transactions.length && index < 5; index++) {
      recentTransactions.add(
        _transactionTile(transactions[index], widget.wallet),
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
              TextButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _WalletHistoryScreen(
                      wallet: widget.wallet,
                      transactions: widget.transactionService,
                      categories: widget.categoryService,
                      onTabSelected: widget.onTabSelected,
                    ),
                  ),
                ),
                child: const Text('See all'),
              ),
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

  void _changeTab(int index) {
    final onTabSelected = widget.onTabSelected;
    Navigator.of(context).popUntil((route) => route.isFirst);
    onTabSelected(index);
  }

  void _addTransaction(TransactionType type) async {
    final input = await showSimpleInputDialog(
      context,
      title: type == TransactionType.income ? 'Add income' : 'Add expense',
      nameLabel: 'Name',
      amountLabel: 'Amount',
      noteLabel: 'Note (optional)',
      categories: widget.categoryService.viewAllCategories(),
      defaultCategoryName: type == TransactionType.income ? 'Salary' : 'Other',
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
      _showMessage(context, error);
    }
  }
}

class _WalletHistoryScreen extends StatefulWidget {
  const _WalletHistoryScreen({
    required this.wallet,
    required this.transactions,
    required this.categories,
    required this.onTabSelected,
  });

  final Wallet wallet;
  final TransactionService transactions;
  final CategoryService categories;
  final ValueChanged<int> onTabSelected;

  @override
  State<_WalletHistoryScreen> createState() => _WalletHistoryScreenState();
}

class _WalletHistoryScreenState extends State<_WalletHistoryScreen> {
  TransactionType? _type;
  String? _category;

  @override
  Widget build(BuildContext context) {
    final items = <Transaction>[];
    for (final item in _walletTransactions(
      widget.wallet,
      widget.transactions,
    )) {
      if (_type != null && item.transactionType != _type) {
        continue;
      }
      if (_category != null && item.category?.name != _category) {
        continue;
      }
      items.add(item);
    }

    final categoryItems = <DropdownMenuItem<String?>>[
      const DropdownMenuItem(value: null, child: Text('All categories')),
    ];
    for (final category in widget.categories.viewAllCategories()) {
      categoryItems.add(
        DropdownMenuItem(value: category.name, child: Text(category.name)),
      );
    }

    final transactionTiles = <Widget>[];
    for (final item in items) {
      transactionTiles.add(_transactionTile(item, widget.wallet));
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
            child: DropdownButtonFormField<String?>(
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

  void _changeTab(int index) {
    final onTabSelected = widget.onTabSelected;
    Navigator.of(context).popUntil((route) => route.isFirst);
    onTabSelected(index);
  }

  Widget _filter(String label, TransactionType? type) => ChoiceChip(
    label: Text(label),
    selected: _type == type,
    onSelected: (_) => setState(() => _type = type),
  );
}

List<Transaction> _walletTransactions(
  Wallet wallet,
  TransactionService service,
) {
  final transactions = <Transaction>[];

  for (final transaction in service.viewAllTransactions()) {
    if (transaction.sourceWallet == wallet ||
        transaction.destinationWallet == wallet) {
      transactions.add(transaction);
    }
  }

  transactions.sort((first, second) {
    return second.createdAt.compareTo(first.createdAt);
  });

  return transactions;
}

Widget _transactionTile(Transaction transaction, Wallet wallet) {
  final incoming =
      transaction.transactionType == TransactionType.income ||
      (transaction.transactionType == TransactionType.transfer &&
          transaction.destinationWallet == wallet);
  return Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: incoming
            ? const Color(0xFFE6F3EC)
            : const Color(0xFFFFEFEC),
        child: Icon(
          incoming ? Icons.south_west_rounded : Icons.north_east_rounded,
          color: incoming ? const Color(0xFF21866A) : const Color(0xFFD66A55),
          size: 20,
        ),
      ),
      title: Text(
        transaction.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${transaction.category?.name ?? 'Transfer'} · '
        '${transaction.createdAt.day}/${transaction.createdAt.month}',
      ),
      trailing: Text(
        '${incoming ? '+' : '−'}\$${transaction.amount.toStringAsFixed(2)}',
        style: TextStyle(
          color: incoming ? const Color(0xFF21866A) : const Color(0xFFD66A55),
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

void _showMessage(BuildContext context, Exception error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
  );
}
