import 'package:flutter/material.dart';
import 'injection_container.dart' as di;
import 'features/products/presentation/pages/products_page.dart';
import 'features/orders/presentation/pages/orders_page.dart';
import 'features/products/presentation/bloc/product_bloc.dart';
import 'features/orders/presentation/bloc/order_bloc.dart';
import 'features/products/domain/entities/product.dart';
import 'features/products/domain/usecases/get_products.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await di.init();
    runApp(const MyApp());
  } catch (e) {
    runApp(ErrorApp(errorMessage: e.toString()));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Order Analyzer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: ProductsPage(productBloc: di.sl<ProductBloc>()),
      routes: {
        '/orders': (context) => _createOrdersPage(),
      },
    );
  }

  Widget _createOrdersPage() {
    // This is a simplified approach - in a real app, you'd get products from state management
    return FutureBuilder<List<Product>>(
      future: _getProducts(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final orderBloc = OrderBloc(
            analyzeOrder: di.sl(),
            products: snapshot.data!,
          );
          return OrdersPage(orderBloc: orderBloc);
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Future<List<Product>> _getProducts() async {
    final getProducts = di.sl<GetProducts>();
    return await getProducts();
  }
}

class ErrorApp extends StatelessWidget {
  final String errorMessage;

  const ErrorApp({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Configuration Error',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Please check your configuration file at config/app_config.json',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}