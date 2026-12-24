import 'package:flutter/material.dart';

import '../../../model/saving_goal.dart';
import '../../../model/transaction.dart';
import '../../../service/saving_goal_service.dart';
import '../../../service/wallet_service.dart';
import '../../widgets/app_navigation_bar.dart';
import '../../widgets/simple_input_dialog.dart';
import '../../widgets/show_error_message.dart';

class GoalDetailScreen extends StatefulWidget {
  const GoalDetailScreen({
    required this.goal,
    required this.service,
    required this.walletService,
    required this.onChanged,
    required this.onTabSelected,
    super.key,
  });

  final SavingGoal goal;
  final SavingGoalService service;
  final WalletService walletService;
  final VoidCallback onChanged;
  final ValueChanged<int> onTabSelected;

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final contributions = <Transaction>[];
    for (final transaction
        in widget.service.transactionService.viewAllTransactions()) {
      if (transaction.savingGoalDestination == goal &&
          transaction.transactionType == TransactionType.transfer) {
        contributions.add(transaction);
      }
    }

    var progress = goal.currentBalance / goal.targetAmount;
    if (progress > 1) progress = 1;
    if (progress < 0) progress = 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Goal Pocket detail')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: CircleAvatar(
              radius: 34,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.savings_rounded,
                size: 34,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          Card(
            color: const Color(0xFFE6E8E7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          goal.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          goal.status == GoalStatus.completed
                              ? 'Completed'
                              : 'In progress',
                        ),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                      ),
                    ],
                  ),
                  if (goal.note != null && goal.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      goal.note!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _amountRow('Target amount', goal.targetAmount),
                  const SizedBox(height: 10),
                  _amountRow('Saved amount', goal.currentBalance),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('${(progress * 100).round()}%'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Funded from',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (contributions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('No contributions yet.'),
            ),
          for (final transaction in contributions)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  child: const Icon(Icons.account_balance_wallet_outlined),
                ),
                title: Text(transaction.sourceWallet.name),
                subtitle: Text(_dateLabel(transaction.createdAt)),
                trailing: Text(
                  '\$${transaction.amount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: goal.status == GoalStatus.completed ? null : _addMoney,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Money'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: goal.status == GoalStatus.completed ? null : _complete,
            child: const Text('Complete Goal'),
          ),
        ],
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: 0,
        onDestinationSelected: _changeTab,
      ),
    );
  }

  Widget _amountRow(String label, double amount) => Row(
    children: [
      Expanded(child: Text(label)),
      Text(
        '\$${amount.toStringAsFixed(2)}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ],
  );

  void _changeTab(int index) {
    final onTabSelected = widget.onTabSelected;
    Navigator.of(context).popUntil((route) => route.isFirst);
    onTabSelected(index);
  }

  Future<void> _addMoney() async {
    final wallets = widget.walletService.getAllWallets();
    if (wallets.isEmpty) return;

    final input = await showSimpleInputDialog(
      context,
      title: 'Add Money',
      subtitle: 'to ${widget.goal.name}',
      amountLabel: 'Amount',
      wallets: wallets,
    );
    if (input == null || !mounted) return;

    try {
      widget.service.addMoney(
        goalId: widget.goal.id!,
        amount: input.amount,
        source: input.wallet!,
      );
      setState(() {});
      widget.onChanged();
    } on Exception catch (error) {
      showErrorMessage(context, error);
    }
  }

  Future<void> _complete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete goal?'),
        content: const Text('Do you want to complete this goal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      widget.service.completeGoal(goalId: widget.goal.id!);
      setState(() {});
      widget.onChanged();
    } on Exception catch (error) {
      showErrorMessage(context, error);
    }
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
