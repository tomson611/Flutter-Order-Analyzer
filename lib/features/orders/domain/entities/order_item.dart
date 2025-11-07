class OrderItem {
  final String name;
  final int quantity;
  final String? matchedProductTitle;
  final double? unitPrice;
  final bool isMatched;

  const OrderItem({
    required this.name,
    required this.quantity,
    this.matchedProductTitle,
    this.unitPrice,
    this.isMatched = false,
  });

  double get totalPrice => (unitPrice ?? 0) * quantity;

  OrderItem copyWith({
    String? name,
    int? quantity,
    String? matchedProductTitle,
    double? unitPrice,
    bool? isMatched,
  }) {
    return OrderItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      matchedProductTitle: matchedProductTitle ?? this.matchedProductTitle,
      unitPrice: unitPrice ?? this.unitPrice,
      isMatched: isMatched ?? this.isMatched,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'matched_product_title': matchedProductTitle,
      'unit_price': unitPrice != null ? double.parse(unitPrice!.toStringAsFixed(2)) : null,
      'total_price': double.parse(totalPrice.toStringAsFixed(2)),
      'is_matched': isMatched,
    };
  }
}