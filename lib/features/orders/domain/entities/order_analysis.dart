import 'order_item.dart';

class OrderAnalysis {
  final List<OrderItem> items;
  final double totalAmount;
  final DateTime analyzedAt;

  const OrderAnalysis({
    required this.items,
    required this.totalAmount,
    required this.analyzedAt,
  });

  List<OrderItem> get matchedItems => items.where((item) => item.isMatched).toList();
  List<OrderItem> get unmatchedItems => items.where((item) => !item.isMatched).toList();

  Map<String, dynamic> toJson() {
    return {
      'analyzed_at': analyzedAt.toIso8601String(),
      'total_items': items.length,
      'matched_items_count': matchedItems.length,
      'unmatched_items_count': unmatchedItems.length,
      'total_amount': double.parse(totalAmount.toStringAsFixed(2)),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}