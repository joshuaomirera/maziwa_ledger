import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/models/transaction.dart';
import 'package:maziwa_ledger/services/database_service.dart';

final transactionProvider = StateNotifierProvider<TransactionNotifier, AsyncValue<List<Transaction>>>((ref) {
  return TransactionNotifier();
});

class TransactionNotifier extends StateNotifier<AsyncValue<List<Transaction>>> {
  TransactionNotifier() : super(const AsyncValue.loading()) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    state = const AsyncValue.loading();
    try {
      final transactions = await DatabaseService.getAllTransactions();
      state = AsyncValue.data(transactions);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      // Calculate balance after for the new transaction.
      final currentBalance = await DatabaseService.calculateCurrentBalance();
      final newTransaction = Transaction(
        timestamp: transaction.timestamp,
        amount: transaction.amount,
        type: transaction.type,
        method: transaction.method,
        reference: transaction.reference,
        quantity: transaction.quantity,
        notes: transaction.notes,
        balanceAfter: currentBalance + transaction.amount,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.addTransaction(newTransaction);
      await DatabaseService.recalculateBalances();
      await loadTransactions();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      final updatedTransaction = Transaction(
        id: transaction.id,
        timestamp: transaction.timestamp,
        amount: transaction.amount,
        type: transaction.type,
        method: transaction.method,
        reference: transaction.reference,
        quantity: transaction.quantity,
        notes: transaction.notes,
        balanceAfter: transaction.balanceAfter,
        createdAt: transaction.createdAt,
        updatedAt: transaction.updatedAt,
      );
      await DatabaseService.updateTransaction(updatedTransaction);
      await DatabaseService.recalculateBalances();
      await loadTransactions();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await DatabaseService.deleteTransaction(id);
      await loadTransactions();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final balanceProvider = FutureProvider<double>((ref) async {
  return await DatabaseService.calculateCurrentBalance();
});