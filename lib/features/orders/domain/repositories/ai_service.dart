import '../entities/order_item.dart';

abstract class AIService {
  Future<List<OrderItem>> analyzeOrderText(String orderText);
}