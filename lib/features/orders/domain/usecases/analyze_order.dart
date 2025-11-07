import '../entities/order_analysis.dart';
import '../repositories/ai_service.dart';
import '../../../products/domain/entities/product.dart';

class AnalyzeOrder {
  final AIService aiService;

  AnalyzeOrder(this.aiService);

  Future<OrderAnalysis> call(String orderText, List<Product> products) async {
    // Get AI analysis
    final aiItems = await aiService.analyzeOrderText(orderText);
    
    // Match with products
    final matchedItems = aiItems.map((aiItem) {
      final matchedProduct = _findBestMatch(aiItem.name, products);
      
      if (matchedProduct != null) {
        return aiItem.copyWith(
          matchedProductTitle: matchedProduct.title,
          unitPrice: matchedProduct.price,
          isMatched: true,
        );
      }
      
      return aiItem;
    }).toList();

    // Calculate total
    final totalAmount = matchedItems
        .where((item) => item.isMatched)
        .fold<double>(0, (sum, item) => sum + item.totalPrice);

    return OrderAnalysis(
      items: matchedItems,
      totalAmount: totalAmount,
      analyzedAt: DateTime.now(),
    );
  }

  Product? _findBestMatch(String itemName, List<Product> products) {
    final lowerItemName = itemName.toLowerCase();
    
    // Exact match first
    for (final product in products) {
      if (product.title.toLowerCase() == lowerItemName) {
        return product;
      }
    }
    
    // Partial match
    for (final product in products) {
      if (product.title.toLowerCase().contains(lowerItemName) ||
          lowerItemName.contains(product.title.toLowerCase())) {
        return product;
      }
    }
    
    // Check if any word matches
    final itemWords = lowerItemName.split(' ');
    for (final product in products) {
      final productWords = product.title.toLowerCase().split(' ');
      for (final itemWord in itemWords) {
        for (final productWord in productWords) {
          if (itemWord.length > 2 && productWord.contains(itemWord)) {
            return product;
          }
        }
      }
    }
    
    return null;
  }
}