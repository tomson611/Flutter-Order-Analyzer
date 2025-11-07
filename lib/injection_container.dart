import 'package:http/http.dart' as http;
import 'core/config/app_config.dart';
import 'features/products/data/datasources/product_remote_data_source.dart';
import 'features/products/data/repositories/product_repository_impl.dart';
import 'features/products/domain/repositories/product_repository.dart';
import 'features/products/domain/usecases/get_products.dart';
import 'features/products/presentation/bloc/product_bloc.dart';
import 'features/orders/data/services/gemini_service.dart';
import 'features/orders/domain/repositories/ai_service.dart';
import 'features/orders/domain/usecases/analyze_order.dart';

// Simple service locator without external dependencies
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  final Map<Type, dynamic> _services = {};

  T call<T>() {
    if (_services.containsKey(T)) {
      return _services[T] as T;
    }
    throw Exception('Service of type $T not found');
  }

  void registerLazySingleton<T>(T instance) {
    _services[T] = instance;
  }
}

final sl = ServiceLocator();

Future<void> init() async {
  // Load configuration
  final config = await AppConfig.loadConfig();
  sl.registerLazySingleton<AppConfig>(config);

  // HTTP client
  final httpClient = http.Client();
  sl.registerLazySingleton<http.Client>(httpClient);

  // Data source -> Repository -> Use case chain
  final remoteDataSource = ProductRemoteDataSource(
    client: httpClient,
    baseUrl: config.apiBaseUrl,
  );
  final productRepository = ProductRepositoryImpl(remoteDataSource: remoteDataSource);
  final getProducts = GetProducts(productRepository);
  sl.registerLazySingleton<ProductRepository>(productRepository);
  sl.registerLazySingleton<GetProducts>(getProducts);

  // BLoC(s)
  final productBloc = ProductBloc(getProducts: getProducts);
  sl.registerLazySingleton<ProductBloc>(productBloc);

  // AI service (Gemini only)
  final aiService = GeminiService(config: config, client: httpClient);
  final analyzeOrder = AnalyzeOrder(aiService);
  sl.registerLazySingleton<AIService>(aiService);
  sl.registerLazySingleton<AnalyzeOrder>(analyzeOrder);
}