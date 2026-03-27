import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/providers/transaction_provider.dart';
import 'package:maziwa_ledger/utils/constants.dart';
import 'package:maziwa_ledger/widgets/transaction_list_item.dart';

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends ConsumerState<TransactionHistoryScreen> {
  String? filterType;

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: filterType == null,
                  onSelected: (selected) {
                    setState(() {
                      filterType = null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Purchases'),
                  selected: filterType == AppConstants.transactionTypeConsumption,
                  onSelected: (selected) {
                    setState(() {
                      filterType = selected ? AppConstants.transactionTypeConsumption : null;
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Payments'),
                  selected: filterType == AppConstants.transactionTypePayment,
                  onSelected: (selected) {
                    setState(() {
                      filterType = selected ? AppConstants.transactionTypePayment : null;
                    });
                  },
                ),
              ],
            ),
          ),

          // Transaction List
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                final filteredTransactions = filterType == null
                    ? transactions
                    : transactions.where((t) => t.type == filterType).toList();

                if (filteredTransactions.isEmpty) {
                  return const Center(child: Text('No transactions found'));
                }

                return ListView.builder(
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = filteredTransactions[index];
                    return TransactionListItem(transaction: transaction);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}