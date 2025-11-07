import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/product.dart';

class ProductRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ProductRemoteDataSource({
    required this.client,
    required this.baseUrl,
  });

  Future<List<Product>> getProducts() async {
    final response = await client.get(
      Uri.parse('$baseUrl/products?limit=50'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final products = (data['products'] as List)
          .map((json) => Product.fromJson(json))
          .toList();
      return products;
    } else {
      throw Exception('Failed to load products: ${response.statusCode}');
    }
  }
}