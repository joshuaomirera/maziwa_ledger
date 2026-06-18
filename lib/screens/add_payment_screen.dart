import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/models/transaction.dart';
import 'package:maziwa_ledger/providers/transaction_provider.dart';
import 'package:maziwa_ledger/utils/constants.dart';

class AddPaymentScreen extends ConsumerStatefulWidget {
  const AddPaymentScreen({super.key});

  @override
  ConsumerState<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends ConsumerState<AddPaymentScreen> {
  DateTime selectedDate = DateTime.now();
  double amount = 0.0;
  String method = AppConstants.paymentMethodCash;
  String reference = '';
  String notes = '';
  String? referenceError;

  bool get isMpesa => method == AppConstants.paymentMethodMpesa;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Payment'),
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

            // Amount
            TextField(
              decoration: const InputDecoration(
                labelText: 'Amount (KES)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                amount = double.tryParse(value) ?? 0.0;
              },
            ),

            const SizedBox(height: 16),

            // Payment Method
            const Text('Payment Method:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: AppConstants.paymentMethodCash, label: Text('Cash')),
                ButtonSegment(value: AppConstants.paymentMethodMpesa, label: Text('M-Pesa')),
              ],
              selected: {method},
              onSelectionChanged: (Set<String> selected) {
                setState(() {
                  method = selected.first;
                });
              },
            ),

            const SizedBox(height: 16),

            // Reference/Notes
            if (isMpesa)
              TextField(
                decoration: InputDecoration(
                  labelText: 'M-Pesa Transaction ID',
                  border: const OutlineInputBorder(),
                  errorText: referenceError,
                ),
                onChanged: (value) {
                  setState(() {
                    reference = value.trim();
                    referenceError = null;
                  });
                },
              )
            else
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
                onPressed: amount > 0
                    ? () async {
                        final balanceState = ref.read(balanceProvider);

                        if (balanceState is! AsyncData<double>) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Balance is loading, please try again')),
                          );
                          return;
                        }

                        if (isMpesa) {
                          final validReference = RegExp(r'^[A-Za-z0-9]{10,12}\$');
                          if (!validReference.hasMatch(reference)) {
                            setState(() {
                              referenceError = 'Enter a 10-12 character alphanumeric M-Pesa ID';
                            });
                            return;
                          }
                        }

                        final currentBalance = balanceState.value;
                        final newBalance = currentBalance + amount;

                        final transaction = Transaction(
                          timestamp: selectedDate,
                          amount: amount,
                          type: AppConstants.transactionTypePayment,
                          method: method,
                          reference: isMpesa ? reference : (notes.isEmpty ? null : notes),
                          balanceAfter: newBalance,
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );

                        await ref.read(transactionProvider.notifier).addTransaction(transaction);
                        if (!mounted) return;
                        Navigator.pop(context);
                      }
                    : null,
                child: const Text('Save Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}