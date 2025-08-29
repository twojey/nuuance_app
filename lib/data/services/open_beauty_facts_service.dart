import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nuuance/domain/entities/product.dart';

class OpenBeautyFactsService {
  static const String _baseUrl = 'https://world.openbeautyfacts.org/api/v2';
  static const Map<String, String> _defaultHeaders = {
    'User-Agent': 'Nuuance - Android - Version 1.0',
    'Accept': 'application/json',
  };

  final http.Client _client;

  OpenBeautyFactsService({http.Client? client}) : _client = client ?? http.Client();

  Future<Product?> getProductByBarcode(String barcode) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/product/$barcode.json'),
        headers: _defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 1) { // 1 means product found
          return Product.fromJson(data);
        }
      } else if (response.statusCode == 404) {
        // Product not found
        return null;
      }
      
      // If we get here, there was an error
      throw Exception('Failed to fetch product: ${response.statusCode} - ${response.body}');
    } catch (e) {
      throw Exception('Error fetching product: $e');
    }
  }

  Future<List<Product>> searchProducts(String query, {int page = 1, int pageSize = 20}) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/search?search_terms=$query&page=$page&page_size=$pageSize&json=1'),
        headers: _defaultHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['products'] != null) {
          final List<dynamic> productsJson = data['products'];
          return productsJson.map((json) => Product.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      throw Exception('Error searching products: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
