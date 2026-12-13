import '../models/receipt_model.dart';

class ReceiptParserService {
  /// Parsing teks hasil OCR menjadi RecognizedReceipt.
  RecognizedReceipt parse(String text) {
    final cleanText = text.trim();

    if (cleanText.isEmpty) {
      return RecognizedReceipt(
        storeName: 'Toko Tidak Diketahui',
        total: 0,
        purchaseDate: null,
        items: [],
        rawText: '',
      );
    }

    final lines = cleanText
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final storeName = _extractStoreName(lines);

    final total = _extractTotal(cleanText);

    final purchaseDate = _extractDate(cleanText);

    final items = _extractItems(lines);

    return RecognizedReceipt(
      storeName: storeName,
      total: total,
      purchaseDate: purchaseDate,
      items: items,
      rawText: cleanText,
    );
  }

  /// Mengambil nama toko.
  ///
  /// Untuk versi sederhana:
  /// nama toko dianggap sebagai baris pertama.
  String _extractStoreName(List<String> lines) {
    if (lines.isEmpty) {
      return 'Toko Tidak Diketahui';
    }

    return lines.first;
  }

  /// Mencari total pembayaran.
  double _extractTotal(String text) {
    final totalRegex = RegExp(
      r'(total|jumlah|bayar|amount|grand\s*total)'
      r'\s*[:\-]?\s*'
      r'(?:rp\.?\s*)?'
      r'([0-9.,]+)',
      caseSensitive: false,
    );

    final match = totalRegex.firstMatch(text);

    if (match == null) {
      return 0;
    }

    final value = match.group(2);

    if (value == null) {
      return 0;
    }

    return _parseIndonesianNumber(value);
  }

  /// Mencari tanggal dalam format:
  ///
  /// 31/08/2026
  /// 31-08-2026
  /// 31.08.2026
  DateTime? _extractDate(String text) {
    final dateRegex = RegExp(
      r'(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})',
    );

    final match = dateRegex.firstMatch(text);

    if (match == null) {
      return null;
    }

    try {
      final day = int.parse(match.group(1)!);
      final month = int.parse(match.group(2)!);

      int year = int.parse(match.group(3)!);

      if (year < 100) {
        year += 2000;
      }

      final result = DateTime(year, month, day);

      // Memastikan tanggal valid.
      if (result.year != year ||
          result.month != month ||
          result.day != day) {
        return null;
      }

      return result;
    } catch (_) {
      return null;
    }
  }

  /// Mencoba mengambil item dari baris yang bentuknya:
  ///
  /// Nasi Goreng 15000
  /// Es Teh 5000
  List<ReceiptItem> _extractItems(List<String> lines) {
    final List<ReceiptItem> items = [];

    final itemRegex = RegExp(
      r'^(.+?)\s+([0-9][0-9.,]*)$',
    );

    for (final line in lines) {
      final match = itemRegex.firstMatch(line);

      if (match == null) {
        continue;
      }

      final name = match.group(1)?.trim();

      final priceText = match.group(2);

      if (name == null ||
          name.isEmpty ||
          priceText == null) {
        continue;
      }

      // Jangan memasukkan baris TOTAL sebagai item.
      final lowerName = name.toLowerCase();

      if (lowerName.contains('total') ||
          lowerName.contains('jumlah') ||
          lowerName.contains('bayar')) {
        continue;
      }

      final price = _parseIndonesianNumber(priceText);

      if (price <= 0) {
        continue;
      }

      items.add(
        ReceiptItem(
          name: name,
          price: price,
          quantity: 1,
        ),
      );
    }

    return items;
  }

  /// Mengubah angka Indonesia:
  ///
  /// 25.000 -> 25000
  /// 1.500.000 -> 1500000
  ///
  /// Jika terdapat koma desimal:
  /// 25,50 -> 25.5
  double _parseIndonesianNumber(String value) {
    var normalized = value.trim();

    normalized = normalized
        .replaceAll('Rp', '')
        .replaceAll('rp', '')
        .replaceAll(' ', '');

    // Jika mempunyai titik dan koma,
    // asumsi titik sebagai pemisah ribuan
    // dan koma sebagai desimal.
    if (normalized.contains('.') &&
        normalized.contains(',')) {
      normalized = normalized.replaceAll('.', '');
      normalized = normalized.replaceAll(',', '.');
    } else if (normalized.contains(',')) {
      final parts = normalized.split(',');

      if (parts.length == 2 &&
          parts[1].length <= 2) {
        normalized = normalized.replaceAll(',', '.');
      } else {
        normalized = normalized.replaceAll(',', '');
      }
    } else if (normalized.contains('.')) {
      final parts = normalized.split('.');

      // Contoh:
      // 25.000 = 25000
      if (parts.length > 1 &&
          parts.last.length == 3) {
        normalized = normalized.replaceAll('.', '');
      }
    }

    return double.tryParse(normalized) ?? 0;
  }
}