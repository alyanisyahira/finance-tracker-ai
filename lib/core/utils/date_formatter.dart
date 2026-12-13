import 'package:intl/intl.dart';

class DateFormatter {
  // Format tanggal menjadi:
  // 31 Agu 2026
  static final DateFormat _dateFormat =
      DateFormat('dd MMM yyyy', 'id_ID');

  // Format tanggal dan waktu:
  // 31 Agu 2026, 22:30
  static final DateFormat _dateTimeFormat =
      DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

  /// Mengubah DateTime menjadi String tanggal.
  static String format(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Mengubah DateTime menjadi String tanggal + waktu.
  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }
}