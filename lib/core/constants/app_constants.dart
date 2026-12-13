import 'package:flutter/material.dart';

class AppConstants {
  static const Color primaryColor = Color(0xFF4CAF50);
  static const Color accentColor = Color(0xFF2196F3);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFF44336);

  static const List<String> expenseCategories = [
    'Makanan & Minuman',
    'Transportasi',
    'Belanja',
    'Hiburan',
    'Kesehatan',
    'Pendidikan',
    'Tagihan',
    'Lainnya',
  ];

  static const List<String> incomeCategories = [
    'Gaji',
    'Bonus',
    'Investasi',
    'Lainnya',
  ];

  static const String databaseName = 'finance_tracker.db';

  // Regex untuk parsing struk
  static const String totalRegex = r'(total|jumlah|bayar|amount|summe|gesamt)[\s:]*([0-9,.]+\s*[0-9]{0,2})';
  static const String productRegex = r'^([a-zA-Z0-9\s]+?)\s+([0-9,.]+\s*[0-9]{0,2})$';
  static const String dateRegex = r'(\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{2,4})';
}