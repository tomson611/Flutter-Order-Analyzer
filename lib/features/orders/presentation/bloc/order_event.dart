abstract class OrderEvent {}

class AnalyzeOrderText extends OrderEvent {
  final String orderText;

  AnalyzeOrderText(this.orderText);
}

class ClearAnalysis extends OrderEvent {}