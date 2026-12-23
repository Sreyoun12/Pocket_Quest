import 'package:flutter/material.dart';

import 'app_data.dart';
import 'screens/goal_screen.dart';
import 'screens/report_screen.dart';
import 'screens/wallet_screen.dart';
import 'theme.dart';
import 'widgets/app_navigation_bar.dart';

class PocketQuestApp extends StatelessWidget {
  const PocketQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const PocketQuestShell(),
    );
  }
}

class PocketQuestShell extends StatefulWidget {
  const PocketQuestShell({super.key});

  @override
  State<PocketQuestShell> createState() => _PocketQuestShellState();
}

class _PocketQuestShellState extends State<PocketQuestShell> {
  final _data = AppData();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      GoalScreen(
        savingGoalService: _data.savingGoalService,
        walletService: _data.walletService,
        onChanged: _refresh,
        onTabSelected: _selectTab,
      ),
      WalletScreen(
        walletService: _data.walletService,
        transactionService: _data.transactionService,
        categoryService: _data.categoryService,
        onChanged: _refresh,
        onTabSelected: _selectTab,
      ),
      ReportScreen(
        walletService: _data.walletService,
        transactionService: _data.transactionService,
        savingGoalService: _data.savingGoalService,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }
}
