import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/currency_formatter.dart';
import '../providers/analysis_provider.dart';
import '../providers/transaction_provider.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  Future<void> _analyze(BuildContext context) async {
    final transactionProvider =
        context.read<TransactionProvider>();

    final analysisProvider =
        context.read<AnalysisProvider>();

    final expenseData =
        transactionProvider.getCategorySummary(
      type: 'expense',
    );

    if (expenseData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Belum ada data pengeluaran untuk dianalisis.',
          ),
        ),
      );

      return;
    }

    await analysisProvider.analyzeExpenses(
      expenseData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysisProvider =
        context.watch<AnalysisProvider>();

    final transactionProvider =
        context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Analisis Pengeluaran',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              _buildExpenseSummary(
                transactionProvider,
              ),

              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed:
                    analysisProvider.isLoading
                        ? null
                        : () => _analyze(context),
                icon: analysisProvider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.auto_awesome,
                      ),
                label: Text(
                  analysisProvider.isLoading
                      ? 'AI sedang menganalisis...'
                      : 'Analisis dengan AI',
                ),
              ),

              const SizedBox(height: 20),

              if (analysisProvider.error !=
                  null)
                _buildError(
                  analysisProvider.error!,
                ),

              if (analysisProvider.analysis !=
                  null)
                _buildAnalysis(
                  analysisProvider.analysis!,
                ),

              if (analysisProvider.analysis ==
                      null &&
                  analysisProvider.error ==
                      null)
                _buildInformation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseSummary(
    TransactionProvider provider,
  ) {
    final summary =
        provider.getCategorySummary(
      type: 'expense',
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Pengeluaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Total pengeluaran: '
              '${CurrencyFormatter.format(provider.totalExpense)}',
            ),

            const SizedBox(height: 16),

            if (summary.isEmpty)
              const Text(
                'Belum ada pengeluaran.',
              )
            else
              ...summary.entries.map(
                (entry) {
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                            entry.value,
                          ),
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysis(
    dynamic analysis,
  ) {
    return Column(
      children: [
        _buildAnalysisCard(
          title: 'Ringkasan',
          icon: Icons.summarize,
          child: Text(
            analysis.summary,
          ),
        ),

        const SizedBox(height: 12),

        _buildAnalysisCard(
          title: 'Rekomendasi',
          icon: Icons.lightbulb_outline,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              ...analysis.recommendations
                  .asMap()
                  .entries
                  .map(
                (entry) {
                  return Padding(
                    padding:
                        const EdgeInsets.only(
                      bottom: 8,
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.key + 1}. ',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry.value,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        _buildAnalysisCard(
          title: 'Prediksi Cash Flow',
          icon: Icons.trending_up,
          child: Text(
            analysis.prediction,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Dianalisis pada: '
          '${analysis.timestamp.day}/'
          '${analysis.timestamp.month}/'
          '${analysis.timestamp.year}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          error,
          style: const TextStyle(
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _buildInformation() {
    return Card(
      color: Colors.blue.shade50,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Masukkan beberapa transaksi pengeluaran '
          'terlebih dahulu, kemudian tekan '
          '"Analisis dengan AI".',
        ),
      ),
    );
  }
}