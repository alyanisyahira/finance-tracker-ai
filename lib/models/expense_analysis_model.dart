class ExpenseAnalysis {
  final String summary;
  final List<String> recommendations;
  final String prediction;
  final DateTime timestamp;

  const ExpenseAnalysis({
    required this.summary,
    required this.recommendations,
    required this.prediction,
    required this.timestamp,
  });

  /// Mengubah data JSON menjadi object ExpenseAnalysis.
  factory ExpenseAnalysis.fromJson(
    Map<String, dynamic> json,
  ) {
    return ExpenseAnalysis(
      summary: json['summary']?.toString() ??
          'Tidak ada ringkasan.',

      recommendations:
          (json['recommendations'] as List?)
                  ?.map((item) => item.toString())
                  .toList() ??
              const [],

      prediction: json['prediction']?.toString() ??
          'Tidak ada prediksi.',

      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(
                json['timestamp'].toString(),
              ) ??
              DateTime.now()
          : DateTime.now(),
    );
  }

  /// Mengubah object menjadi Map.
  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'recommendations': recommendations,
      'prediction': prediction,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}