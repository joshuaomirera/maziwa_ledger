import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maziwa_ledger/models/transaction.dart';
import 'package:maziwa_ledger/utils/constants.dart';

class TransactionListItem extends StatelessWidget {
  final Transaction transaction;

  const TransactionListItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isPayment = transaction.type == AppConstants.transactionTypePayment;
    final amountText = isPayment
        ? '+${Formatters.currencyFormatter.format(transaction.amount)}'
        : Formatters.currencyFormatter.format(transaction.amount);

    return ListTile(
      leading: Icon(
        isPayment ? Icons.payment : Icons.local_drink,
        color: isPayment ? Colors.green : Colors.red,
      ),
      title: Text(
        isPayment ? 'Payment' : 'Milk Purchase (${transaction.quantity}L)',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Formatters.dateFormatter.format(transaction.timestamp)),
          if (transaction.reference != null && transaction.reference!.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    transaction.method == AppConstants.paymentMethodMpesa ? 'M-Pesa: ${transaction.reference}' : transaction.reference!,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 16),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: transaction.reference!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard')),
                    );
                  },
                ),
              ],
            ),
          if (transaction.notes != null && transaction.notes!.isNotEmpty)
            Text('Notes: ${transaction.notes}', style: const TextStyle(fontSize: 12)),
        ],
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            amountText,
            style: TextStyle(
              color: isPayment ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Balance: ${Formatters.currencyFormatter.format(transaction.balanceAfter)}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}