import 'dart:async';
import '../../domain/usecases/get_products.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc {
  final GetProducts getProducts;
  
  final StreamController<ProductEvent> _eventController = StreamController<ProductEvent>();
  final StreamController<ProductState> _stateController = StreamController<ProductState>();

  Stream<ProductState> get state => _stateController.stream;
  Sink<ProductEvent> get add => _eventController.sink;

  ProductBloc({required this.getProducts}) {
    _eventController.stream.listen(_mapEventToState);
  }

  void _mapEventToState(ProductEvent event) async {
    if (event is LoadProducts) {
      _stateController.sink.add(ProductLoading());
      try {
        final products = await getProducts();
        _stateController.sink.add(ProductLoaded(products));
      } catch (e) {
        _stateController.sink.add(ProductError(e.toString()));
      }
    }
  }

  void dispose() {
    _eventController.close();
    _stateController.close();
  }
}