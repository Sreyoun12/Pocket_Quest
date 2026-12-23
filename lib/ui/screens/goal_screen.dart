import 'package:flutter/material.dart';

import '../../model/saving_goal.dart';
import '../../model/transaction.dart';
import '../../service/saving_goal_service.dart';
import '../../service/wallet_service.dart';
import '../widgets/app_navigation_bar.dart';
import '../widgets/simple_input_dialog.dart';

enum _GoalFilter { all, completed, notCompleted }

class GoalScreen extends StatefulWidget {
  const GoalScreen({
    required this.savingGoalService,
    required this.walletService,
    required this.onChanged,
    required this.onTabSelected,
    super.key,
  });

  final SavingGoalService savingGoalService;
  final WalletService walletService;
  final VoidCallback onChanged;
  final ValueChanged<int> onTabSelected;

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final _search = TextEditingController();
  _GoalFilter _filter = _GoalFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goals = widget.savingGoalService.viewAllSavingGoal().where((goal) {
      final matchesName = goal.name.toLowerCase().contains(
        _search.text.toLowerCase(),
      );
      final matchesStatus =
          _filter == _GoalFilter.all ||
          (_filter == _GoalFilter.completed &&
              goal.status == GoalStatus.completed) ||
          (_filter == _GoalFilter.notCompleted &&
              goal.status == GoalStatus.notCompleted);
      return matchesName && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('My Goal Pocket'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search',
                      prefixIcon: Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE7EEEA)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<_GoalFilter>(
                      value: _filter,
                      icon: const Icon(Icons.filter_list_rounded),
                      items: const [
                        DropdownMenuItem(
                          value: _GoalFilter.all,
                          child: Text('All'),
                        ),
                        DropdownMenuItem(
                          value: _GoalFilter.completed,
                          child: Text('Completed'),
                        ),
                        DropdownMenuItem(
                          value: _GoalFilter.notCompleted,
                          child: Text('Not completed'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _filter = value);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: goals.isEmpty
                ? Center(child: _emptyGoals())
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: goals.length,
                    itemBuilder: (context, index) => _goalCard(goals[index]),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 4),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: _createGoal,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Create New Goal'),
        ),
      ),
    );
  }

  Widget _emptyGoals() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36),
    child: Column(
      children: [
        Icon(
          Icons.savings_outlined,
          size: 42,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        const Text(
          'No goals found',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text('Try another search or create a new goal.'),
      ],
    ),
  );

  Widget _goalCard(SavingGoal goal) {
    final progress = (goal.currentBalance / goal.targetAmount).clamp(0.0, 1.0);
    final completed = goal.status == GoalStatus.completed;

    return Card(
      color: const Color(0xFFE6E8E7),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => _GoalDetailScreen(
              goal: goal,
              service: widget.savingGoalService,
              walletService: widget.walletService,
              onTabSelected: widget.onTabSelected,
              onChanged: () {
                setState(() {});
                widget.onChanged();
              },
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.savings_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '\$${goal.currentBalance.toStringAsFixed(0)} / \$${goal.targetAmount.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 6),
              Text(
                completed ? 'Completed' : 'Not complete',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createGoal() async {
    final input = await showSimpleInputDialog(
      context,
      title: 'Create Goal',
      nameLabel: 'Goal name',
      amountLabel: 'Target amount',
      noteLabel: 'Note (optional)',
    );
    if (input == null || !mounted) return;

    try {
      widget.savingGoalService.createSavingGoal(
        goal: SavingGoal(
          id: widget.savingGoalService.goals.length + 1,
          name: input.name,
          note: input.note,
          targetAmount: input.amount,
        ),
      );
      setState(() {});
      widget.onChanged();
    } on Exception catch (error) {
      _showMessage(context, error);
    }
  }

  void _showMessage(BuildContext context, Exception error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
    );
  }
}

class _GoalDetailScreen extends StatefulWidget {
  const _GoalDetailScreen({
    required this.goal,
    required this.service,
    required this.walletService,
    required this.onChanged,
    required this.onTabSelected,
  });

  final SavingGoal goal;
  final SavingGoalService service;
  final WalletService walletService;
  final VoidCallback onChanged;
  final ValueChanged<int> onTabSelected;

  @override
  State<_GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<_GoalDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final contributions = widget.service.transactionService
        .viewAllTransactions()
        .where(
          (transaction) =>
              transaction.savingGoalDestination == goal &&
              transaction.transactionType == TransactionType.transfer,
        )
        .toList();
    final progress = (goal.currentBalance / goal.targetAmount).clamp(0.0, 1.0);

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
                  Row(
                    children: [
                      const Expanded(child: Text('Target amount')),
                      Text(
                        '\$${goal.targetAmount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(child: Text('Saved amount')),
                      Text(
                        '\$${goal.currentBalance.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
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
          ...contributions.map(
            (transaction) => Card(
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

  void _changeTab(int index) {
    final onTabSelected = widget.onTabSelected;
    Navigator.of(context).popUntil((route) => route.isFirst);
    onTabSelected(index);
  }

  void _addMoney() async {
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
      _showMessage(error);
    }
  }

  void _complete() async {
    final confirm = await showDialog<bool>(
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
    if (confirm != true || !mounted) return;

    try {
      widget.service.completeGoal(goalId: widget.goal.id!);
      setState(() {});
      widget.onChanged();
    } on Exception catch (error) {
      _showMessage(error);
    }
  }

  void _showMessage(Exception error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
    );
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
