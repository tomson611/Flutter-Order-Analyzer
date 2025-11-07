import '../../domain/entities/order_analysis.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}

class OrderAnalyzing extends OrderState {}

class OrderAnalyzed extends OrderState {
  final OrderAnalysis analysis;

  OrderAnalyzed(this.analysis);
}

class OrderError extends OrderState {
  final String message;

  OrderError(this.message);
}