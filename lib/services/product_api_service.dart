import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../utils/constants.dart';
import 'api_exception.dart';

class ProductApiService {
  ProductApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Product>> fetchTravelProducts() async {
    final List<Product> result = <Product>[];
    final Set<int> addedIds = <int>{};

    for (final String category in AppConstants.travelProductCategories) {
      final Map<String, dynamic> json = await _getJson(
        '/products/category/$category',
      );
      final List<dynamic> items = json['products'] as List<dynamic>? ?? [];
      for (final dynamic item in items) {
        final Product product = Product.fromJson(item as Map<String, dynamic>);
        if (addedIds.add(product.id)) result.add(product);
      }
    }
    return result;
  }

  Future<Product> fetchProduct(int id) async {
    final Map<String, dynamic> json = await _getJson('/products/$id');
    return Product.fromJson(json);
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final Uri url = Uri.parse('${AppConstants.dummyJsonBaseUrl}$path');
    final http.Response response;
    try {
      response = await _client.get(url).timeout(AppConstants.requestTimeout);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Check your network and tap Retry.',
      );
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on http.ClientException {
      throw const ApiException('Could not reach the server.');
    }

    final int code = response.statusCode;
    if (code == 404) {
      throw ApiException('Item does not exist.', statusCode: code);
    }
    if (code == 401 || code == 403) {
      throw ApiException('Access denied by the server.', statusCode: code);
    }
    if (code >= 500) {
      throw ApiException(
        'The server is having problems. Please retry later.',
        statusCode: code,
      );
    }
    if (code != 200) {
      throw ApiException('Request failed (HTTP $code).', statusCode: code);
    }

    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const ApiException('The server sent unexpected data.');
    }
  }
}
