import 'dart:async';
import '../../domain/usecases/analyze_order.dart';
import '../../../products/domain/entities/product.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc {
  final AnalyzeOrder analyzeOrder;
  final List<Product> products;
  bool _isAnalyzing = false;
  
  final StreamController<OrderEvent> _eventController = StreamController<OrderEvent>();
  // Broadcast to support multiple StreamBuilders listening to the same state stream
  final StreamController<OrderState> _stateController = StreamController<OrderState>.broadcast();

  Stream<OrderState> get state => _stateController.stream;
  Sink<OrderEvent> get add => _eventController.sink;

  OrderBloc({required this.analyzeOrder, required this.products}) {
    _eventController.stream.listen(_mapEventToState);
  }

  void _mapEventToState(OrderEvent event) async {
    if (event is AnalyzeOrderText) {
      if (_isAnalyzing) {
        return; // drop repeated clicks while busy
      }
      _isAnalyzing = true;
      _stateController.sink.add(OrderAnalyzing());
      try {
        final analysis = await analyzeOrder(event.orderText, products);
        _stateController.sink.add(OrderAnalyzed(analysis));
      } catch (e) {
        // Extract clean error message without "Exception: " prefix
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring('Exception: '.length);
        }
        _stateController.sink.add(OrderError(errorMessage));
      } finally {
        _isAnalyzing = false;
      }
    } else if (event is ClearAnalysis) {
      _stateController.sink.add(OrderInitial());
    }
  }

  void dispose() {
    _eventController.close();
    _stateController.close();
  }
}