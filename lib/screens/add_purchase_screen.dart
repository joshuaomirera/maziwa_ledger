import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/models/app_settings.dart';
import 'package:maziwa_ledger/models/transaction.dart';
import 'package:maziwa_ledger/providers/settings_provider.dart';
import 'package:maziwa_ledger/providers/transaction_provider.dart';
import 'package:maziwa_ledger/utils/constants.dart';

class AddPurchaseScreen extends ConsumerStatefulWidget {
  const AddPurchaseScreen({super.key});

  @override
  ConsumerState<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends ConsumerState<AddPurchaseScreen> {
  DateTime selectedDate = DateTime.now();
  double quantity = 1.0;
  String notes = '';
  bool isCustom = false;

  final List<double> presets = [1.0, 1.5, 2.0, 3.0, 4.0];

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Milk Purchase'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Picker
            ListTile(
              title: const Text('Date'),
              subtitle: Text(Formatters.dateFormatter.format(selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // Preset Buttons
            const Text('Quick Select:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: presets.map((preset) {
                return ElevatedButton(
                  onPressed: () {
                    setState(() {
                      quantity = preset;
                      isCustom = false;
                    });
                  },
                  child: Text('${preset}L'),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Custom Quantity Slider
            Row(
              children: [
                const Text('Custom:'),
                Checkbox(
                  value: isCustom,
                  onChanged: (value) {
                    setState(() {
                      isCustom = value ?? false;
                    });
                  },
                ),
              ],
            ),
            if (isCustom) ...[
              Slider(
                value: quantity,
                min: 0.5,
                max: 5.0,
                divisions: 9,
                label: '${quantity.toStringAsFixed(1)}L',
                onChanged: (value) {
                  setState(() {
                    quantity = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Quantity (L)',
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(text: quantity.toStringAsFixed(1)),
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  if (parsed != null && parsed >= 0.5 && parsed <= 5.0) {
                    setState(() {
                      quantity = parsed;
                    });
                  }
                },
              ),
            ],

            const SizedBox(height: 16),

            // Cost Preview
            settingsAsync.when(
              data: (settings) {
                if (settings != null) {
                  final cost = quantity * settings.milkPricePerLitre;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Cost: ${Formatters.currencyFormatter.format(cost)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
              loading: () => const CircularProgressIndicator(),
              error: (error, stack) => Text('Error: $error'),
            ),

            const SizedBox(height: 16),

            // Notes
            TextField(
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                notes = value;
              },
            ),

            const Spacer(),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final settingsState = ref.read(settingsProvider);
                  final balanceState = ref.read(balanceProvider);

                  if (settingsState is AsyncData<AppSettings?> && balanceState is AsyncData<double>) {
                    final settings = settingsState.value;
                    final currentBalance = balanceState.value;

                    if (settings == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Settings not loaded yet')),
                      );
                      return;
                    }

                    final cost = quantity * settings.milkPricePerLitre;
                    final newBalance = currentBalance - cost;

                    if (newBalance < -settings.creditLimit) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Purchase would exceed credit limit')),
                      );
                      return;
                    }

                    final transaction = Transaction(
                      timestamp: selectedDate,
                      amount: -cost,
                      type: AppConstants.transactionTypeConsumption,
                      method: AppConstants.paymentMethodNone,
                      quantity: quantity,
                      notes: notes.isEmpty ? null : notes,
                      balanceAfter: newBalance,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                    );

                    await ref.read(transactionProvider.notifier).addTransaction(transaction);
                    if (!mounted) return;
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Data still loading, please wait')),
                    );
                  }
                },
                child: const Text('Save Purchase'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}