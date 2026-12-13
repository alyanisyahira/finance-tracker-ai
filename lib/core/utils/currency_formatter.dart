import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _currencyFormat =
      NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Contoh:
  /// 25000 -> Rp 25.000
  /// 1500000 -> Rp 1.500.000
  static String format(double amount) {
    return _currencyFormat.format(amount);
  }
}