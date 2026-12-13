class RecognizedReceipt {
  final String storeName;
  final double total;
  final DateTime? purchaseDate;
  final List<ReceiptItem> items;
  final String rawText;

  RecognizedReceipt({
    required this.storeName,
    required this.total,
    this.purchaseDate,
    this.items = const [],
    required this.rawText,
  });

  factory RecognizedReceipt.fromJson(Map<String, dynamic> json) {
    return RecognizedReceipt(
      storeName: json['storeName'] ?? 'Unknown Store',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'])
          : null,
      items: (json['items'] as List?)
              ?.map((e) => ReceiptItem.fromJson(e))
              .toList() ??
          [],
      rawText: json['rawText'] ?? '',
    );
  }
}

class ReceiptItem {
  final String name;
  final double price;
  final int quantity;

  ReceiptItem({
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    return ReceiptItem(
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] ?? 1,
    );
  }
}