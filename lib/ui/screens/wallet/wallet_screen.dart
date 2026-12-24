import 'package:flutter/material.dart';

import '../../../model/wallet.dart';
import '../../../service/transaction_service.dart';
import '../../../service/wallet_service.dart';
import '../../widgets/simple_input_dialog.dart';
import '../../widgets/show_error_message.dart';
import 'wallet_detail_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({
    required this.walletService,
    required this.transactionService,
    required this.onChanged,
    required this.onTabSelected,
    super.key,
  });

  final WalletService walletService;
  final TransactionService transactionService;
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
    for (final wallet in wallets) {
      total += wallet.currentBalance;
    }

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('My Wallets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          _totalBalance(total),
          const SizedBox(height: 18),
          const Text('Wallets', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (wallets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Text('Create a wallet to see it here.'),
            ),
          for (final wallet in wallets) _walletCard(wallet),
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

  Widget _totalBalance(double amount) => Container(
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
              const Text('Total (all wallets)', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                '\$${amount.toStringAsFixed(2)}',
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
  );

  Widget _walletCard(Wallet wallet) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (context) => WalletDetailScreen(
            wallet: wallet,
            transactionService: widget.transactionService,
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

  Future<void> _createWallet() async {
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
      showErrorMessage(context, error);
    }
  }
}
