import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtered transactions
  List<Transaction> get expenseTransactions =>
      _transactions.where((t) => t.type == 'expense').toList();

  List<Transaction> get incomeTransactions =>
      _transactions.where((t) => t.type == 'income').toList();

  double get totalExpense => expenseTransactions.fold(0, (sum, t) => sum + t.amount);
  double get totalIncome => incomeTransactions.fold(0, (sum, t) => sum + t.amount);
  double get balance => totalIncome - totalExpense;

  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions = await _dbService.getAllTransactions();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactionsByMonth(int year, int month) async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await _dbService.getTransactionsByMonth(year, month);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTransaction(Transaction transaction) async {
    try {
      final id = await _dbService.insertTransaction(transaction);
      if (id > 0) {
        final newTransaction = transaction.copyWith(id: id);
        _transactions.insert(0, newTransaction);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      final result = await _dbService.deleteTransaction(id);
      if (result > 0) {
        _transactions.removeWhere((t) => t.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  List<Transaction> getByCategory(String category) {
    return _transactions.where((t) => t.category == category).toList();
  }

  double getCategoryTotal(String category, {String type = 'expense'}) {
    return _transactions
        .where((t) => t.category == category && t.type == type)
        .fold(0, (sum, t) => sum + t.amount);
  }

  Map<String, double> getCategorySummary({String type = 'expense'}) {
    final Map<String, double> summary = {};
    for (final transaction in _transactions) {
      if (transaction.type != type) continue;
      summary[transaction.category] =
          (summary[transaction.category] ?? 0) + transaction.amount;
    }
    return summary;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}