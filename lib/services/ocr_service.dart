import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  static final OcrService _instance = OcrService._internal();
  factory OcrService() => _instance;
  OcrService._internal();

  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  /// Pick image from gallery or camera
  Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  /// Extract text from image using Google ML Kit
  Future<String> extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText =
          await _textRecognizer.processImage(inputImage);

      String extractedText = '';
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          extractedText += '${line.text}\n';
        }
      }

      return extractedText.trim();
    } catch (e) {
      print('OCR Error: $e');
      return '';
    }
  }

  /// Extract text and return structured receipt data
  /// Berdasarkan referensi penerapan google_mlkit_text_recognition [citation:1]
  Future<Map<String, dynamic>> extractReceiptData(File imageFile) async {
    final rawText = await extractTextFromImage(imageFile);

    if (rawText.isEmpty) {
      return {
        'success': false,
        'message': 'Tidak ada teks yang terdeteksi pada gambar',
        'rawText': '',
      };
    }

    // Parse data dari teks - implementasi sederhana
    final parsedData = _parseReceiptText(rawText);

    return {
      'success': true,
      'rawText': rawText,
      'storeName': parsedData['storeName'] ?? '',
      'total': parsedData['total'] ?? 0.0,
      'date': parsedData['date'],
      'items': parsedData['items'] ?? [],
    };
  }

  Map<String, dynamic> _parseReceiptText(String text) {
    // Implementasi sederhana: cari total, nama toko, dan tanggal
    // Untuk implementasi lengkap, gunakan receipt_recognition package [citation:4]

    String? storeName;
    double? total;
    DateTime? date;

    // Cari total
    final totalRegex = RegExp(r'(total|jumlah|bayar|amount)[\s:]*([0-9,]+\.?[0-9]*)',
        caseSensitive: false);
    final totalMatch = totalRegex.firstMatch(text);
    if (totalMatch != null) {
      total = double.tryParse(totalMatch.group(2)?.replaceAll(',', '.') ?? '0');
    }

    // Cari nama toko (biasanya di baris pertama)
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isNotEmpty) {
      storeName = lines.first.trim();
    }

    // Cari tanggal
    final dateRegex = RegExp(r'(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})');
    final dateMatch = dateRegex.firstMatch(text);
    if (dateMatch != null) {
      try {
        final day = int.parse(dateMatch.group(1)!);
        final month = int.parse(dateMatch.group(2)!);
        final year = int.parse(dateMatch.group(3)!);
        date = DateTime(year > 2000 ? year : 2000 + year, month, day);
      } catch (_) {}
    }

    return {
      'storeName': storeName,
      'total': total,
      'date': date,
      'items': [],
    };
  }

  void dispose() {
    _textRecognizer.close();
  }
}