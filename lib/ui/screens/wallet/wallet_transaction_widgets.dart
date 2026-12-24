import 'package:flutter/material.dart';

import '../../../model/transaction.dart';
import '../../../model/wallet.dart';
import '../../../service/transaction_service.dart';

List<Transaction> walletTransactionsFor(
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

Widget walletTransactionTile(Transaction transaction, Wallet wallet) {
  final isTransfer = transaction.transactionType == TransactionType.transfer;
  final incoming =
      transaction.transactionType == TransactionType.income ||
      (isTransfer && transaction.destinationWallet == wallet);
  final color = isTransfer
      ? const Color(0xFF5266A8)
      : incoming
      ? const Color(0xFF21866A)
      : const Color(0xFFD66A55);

  return Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: isTransfer
            ? const Color(0xFFE9ECF8)
            : incoming
            ? const Color(0xFFE6F3EC)
            : const Color(0xFFFFEFEC),
        child: Icon(
          isTransfer
              ? Icons.swap_horiz_rounded
              : incoming
              ? Icons.south_west_rounded
              : Icons.north_east_rounded,
          color: color,
          size: 20,
        ),
      ),
      title: Text(
        transaction.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${transaction.category?.label ?? 'Transfer'} · '
        '${transaction.createdAt.day}/${transaction.createdAt.month}',
      ),
      trailing: Text(
        '${incoming ? '+' : '−'}\$${transaction.amount.toStringAsFixed(2)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
