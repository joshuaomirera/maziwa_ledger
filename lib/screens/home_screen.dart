import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/providers/transaction_provider.dart';
import 'package:maziwa_ledger/screens/add_payment_screen.dart';
import 'package:maziwa_ledger/screens/add_purchase_screen.dart';
import 'package:maziwa_ledger/screens/settings_screen.dart';
import 'package:maziwa_ledger/screens/transaction_history_screen.dart';
import 'package:maziwa_ledger/utils/constants.dart';
import 'package:maziwa_ledger/widgets/balance_card.dart';
import 'package:maziwa_ledger/widgets/recent_transactions_list.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(balanceProvider);
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TransactionHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Balance Card
          balanceAsync.when(
            data: (balance) => BalanceCard(balance: balance),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddPurchaseScreen()),
                      );
                    },
                    icon: const Icon(Icons.local_drink),
                    label: const Text('Buy Milk'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddPaymentScreen()),
                      );
                    },
                    icon: const Icon(Icons.payment),
                    label: const Text('Add Payment'),
                  ),
                ),
              ],
            ),
          ),

          // Recent Transactions
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => RecentTransactionsList(transactions: transactions.take(5).toList()),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}