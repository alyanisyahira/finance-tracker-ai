class Transaction {
  final int? id;
  final String title;
  final double amount;
  final String category;
  final String type;
  final DateTime date;
  final String? note;
  final String? receiptImagePath;

  const Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    this.note,
    this.receiptImagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'type': type,
      'date': date.toIso8601String(),
      'note': note,
      'receiptImagePath': receiptImagePath,
    };
  }

  factory Transaction.fromMap(
    Map<String, dynamic> map,
  ) {
    return Transaction(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      type: map['type'] as String,
      date: DateTime.parse(
        map['date'] as String,
      ),
      note: map['note'] as String?,
      receiptImagePath:
          map['receiptImagePath'] as String?,
    );
  }

  Transaction copyWith({
    int? id,
    String? title,
    double? amount,
    String? category,
    String? type,
    DateTime? date,
    String? note,
    String? receiptImagePath,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
      receiptImagePath:
          receiptImagePath ?? this.receiptImagePath,
    );
  }
}