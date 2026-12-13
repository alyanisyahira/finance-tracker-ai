import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';

class TransactionHistoryScreen
    extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends State<TransactionHistoryScreen> {
  @override
  void initState() {
    super.initState();

    // Memuat transaksi setelah widget selesai dibuat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<TransactionProvider>()
          .loadTransactions();
    });
  }

  Future<void> _deleteTransaction(
    Transaction transaction,
  ) async {
    if (transaction.id == null) {
      return;
    }

    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Hapus Transaksi?',
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '"${transaction.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final provider =
        context.read<TransactionProvider>();

    final success =
        await provider.deleteTransaction(
      transaction.id!,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Transaksi berhasil dihapus.'
              : provider.error ??
                  'Gagal menghapus transaksi.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.transactions.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: provider.loadTransactions,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        provider.transactions.length,
                    separatorBuilder:
                        (_, __) =>
                            const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final transaction =
                          provider.transactions[index];

                      return _buildTransactionCard(
                        transaction,
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 72,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada transaksi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan transaksi manual atau '
              'scan struk untuk mulai mencatat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(
    Transaction transaction,
  ) {
    final isIncome =
        transaction.type == 'income';

    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: isIncome
              ? Colors.green.shade100
              : Colors.red.shade100,
          child: Icon(
            isIncome
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            color: isIncome
                ? Colors.green
                : Colors.red,
          ),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(transaction.category),
            const SizedBox(height: 2),
            Text(
              DateFormatter.format(
                transaction.date,
              ),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            Text(
              '${isIncome ? '+' : '-'}'
              '${CurrencyFormatter.format(transaction.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isIncome
                    ? Colors.green
                    : Colors.red,
              ),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () {
                _deleteTransaction(
                  transaction,
                );
              },
              child: const Icon(
                Icons.delete_outline,
                size: 20,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}