import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/providers/settings_provider.dart';
import 'package:maziwa_ledger/utils/constants.dart';

class BalanceCard extends ConsumerWidget {
  final double balance;

  const BalanceCard({super.key, required this.balance});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return settingsAsync.when(
      data: (settings) {
        if (settings == null) return const SizedBox();

        Color cardColor;
        String statusText;
        String balanceText;

        if (balance >= 0) {
          cardColor = Colors.green.shade100;
          statusText = 'Pre-paid';
          balanceText = Formatters.currencyFormatter.format(balance);
        } else {
          final remainingCredit = settings.creditLimit + balance;
          cardColor = remainingCredit > settings.creditWarningThreshold ? Colors.amber.shade100 : Colors.red.shade100;
          statusText = 'Credit Used';
          balanceText = '${Formatters.currencyFormatter.format(balance.abs())} (${Formatters.currencyFormatter.format(remainingCredit)} remaining)';
        }

        return Card(
          color: cardColor,
          margin: const EdgeInsets.all(16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  statusText,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  balanceText,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}