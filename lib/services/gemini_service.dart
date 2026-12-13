import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static GenerativeModel? _model;

  static bool _isInitialized = false;

  static const String _promptTemplate = '''
Anda adalah asisten analisis keuangan pribadi.

Analisis data pengeluaran berikut.

Berikan:
1. Ringkasan singkat pola pengeluaran.
2. Tiga rekomendasi penghematan yang actionable.
3. Prediksi cash flow bulan depan.

Jawaban WAJIB dalam JSON dengan format:

{
  "summary": "ringkasan dalam 1-2 kalimat",
  "recommendations": [
    "rekomendasi 1",
    "rekomendasi 2",
    "rekomendasi 3"
  ],
  "prediction": "prediksi cash flow bulan depan"
}

Data pengeluaran:
{expenseData}
''';

  static void initialize(
    String apiKey,
  ) {
    if (apiKey.trim().isEmpty) {
      _isInitialized = false;
      _model = null;
      return;
    }

    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
      generationConfig:
          GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 500,
      ),
    );

    _isInitialized = true;
  }

  static Future<Map<String, dynamic>>
      analyzeExpenses(
    String expenseSummary,
  ) async {
    if (!_isInitialized ||
        _model == null) {
      return _fallbackAnalysis(
        expenseSummary,
      );
    }

    try {
      final prompt =
          _promptTemplate.replaceAll(
        '{expenseData}',
        expenseSummary,
      );

      final response =
          await _model!.generateContent([
        Content.text(prompt),
      ]);

      final responseText =
          response.text?.trim();

      if (responseText == null ||
          responseText.isEmpty) {
        return _fallbackAnalysis(
          expenseSummary,
        );
      }

      var jsonText = responseText;

      // Gemini terkadang mengembalikan:
      //
      // ```json
      // {...}
      // ```
      //
      // Kita bersihkan tanda tersebut.
      jsonText = jsonText
          .replaceAll(
            '```json',
            '',
          )
          .replaceAll(
            '```',
            '',
          )
          .trim();

      // Cari posisi JSON pertama dan terakhir.
      final startIndex =
          jsonText.indexOf('{');

      final endIndex =
          jsonText.lastIndexOf('}');

      if (startIndex == -1 ||
          endIndex == -1 ||
          endIndex <= startIndex) {
        return _fallbackAnalysis(
          expenseSummary,
        );
      }

      jsonText = jsonText.substring(
        startIndex,
        endIndex + 1,
      );

      final decoded =
          jsonDecode(jsonText);

      if (decoded
          is! Map<String, dynamic>) {
        return _fallbackAnalysis(
          expenseSummary,
        );
      }

      return {
        'success': true,
        'data': decoded,
      };
    } catch (e) {
      return {
        'success': false,
        'error':
            'Gagal melakukan analisis AI: $e',
      };
    }
  }

  static Future<String>
      getFinancialAdvice(
    String userContext,
  ) async {
    if (!_isInitialized ||
        _model == null) {
      return _fallbackAdvice();
    }

    try {
      final prompt = '''
Berikan saran keuangan personal berdasarkan profil berikut:

$userContext

Berikan saran yang spesifik,
praktis, dan mudah dilakukan.
''';

      final response =
          await _model!.generateContent([
        Content.text(prompt),
      ]);

      return response.text ??
          _fallbackAdvice();
    } catch (_) {
      return _fallbackAdvice();
    }
  }

  static Map<String, dynamic>
      _fallbackAnalysis(
    String data,
  ) {
    return {
      'success': true,
      'data': {
        'summary':
            'Analisis sementara berdasarkan data pengeluaran.',
        'recommendations': [
          'Pantau pengeluaran harian secara konsisten.',
          'Buat anggaran bulanan yang realistis.',
          'Identifikasi kategori pengeluaran terbesar.',
        ],
        'prediction':
            'Data belum cukup untuk membuat prediksi yang akurat.',
      },
    };
  }

  static String _fallbackAdvice() {
    return '''
Tips keuangan:
Mulai dengan mencatat semua pengeluaran kecil,
buat anggaran bulanan,
dan evaluasi kategori pengeluaran terbesar.
''';
  }
}