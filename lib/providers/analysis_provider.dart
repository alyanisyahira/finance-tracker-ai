import 'package:flutter/material.dart';

import '../models/expense_analysis_model.dart';
import '../services/gemini_service.dart';

class AnalysisProvider extends ChangeNotifier {
  ExpenseAnalysis? _analysis;

  bool _isLoading = false;

  String? _error;

  ExpenseAnalysis? get analysis => _analysis;

  bool get isLoading => _isLoading;

  String? get error => _error;

  Future<void> analyzeExpenses(
    Map<String, double> expenseData,
  ) async {
    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      final expenseSummary = expenseData.entries
          .map(
            (entry) =>
                '- ${entry.key}: Rp ${entry.value.toStringAsFixed(0)}',
          )
          .join('\n');

      final result =
          await GeminiService.analyzeExpenses(
        expenseSummary,
      );

      final success = result['success'] == true;

      if (success) {
        final data =
            Map<String, dynamic>.from(
          result['data'] as Map,
        );

        final recommendations =
            data['recommendations'];

        _analysis = ExpenseAnalysis(
          summary:
              data['summary']?.toString() ??
                  'Analisis selesai.',

          recommendations:
              recommendations is List
                  ? recommendations
                      .map(
                        (item) => item.toString(),
                      )
                      .toList()
                  : <String>[],

          prediction:
              data['prediction']?.toString() ??
                  'Prediksi tidak tersedia.',

          timestamp: DateTime.now(),
        );
      } else {
        _error =
            result['error']?.toString() ??
                'Gagal menganalisis data.';
      }
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
    } finally {
      _isLoading = false;

      notifyListeners();
    }
  }

  Future<String> getPersonalAdvice(
    String userProfile,
  ) async {
    return GeminiService.getFinancialAdvice(
      userProfile,
    );
  }

  void clearAnalysis() {
    _analysis = null;

    _error = null;

    notifyListeners();
  }
}