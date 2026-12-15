import 'package:material_ui/material_ui.dart';

import '../models/load_status.dart';
import '../models/product.dart';
import '../services/api_exception.dart';
import '../services/product_api_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider({required ProductApiService api}) : _api = api;

  final ProductApiService _api;

  LoadStatus _status = LoadStatus.initial;
  List<Product> _products = const <Product>[];
  String? _errorMessage;
  String? _selectedCategory;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get selectedCategory => _selectedCategory;

  List<Product> get products => _selectedCategory == null
      ? _products
      : _products
            .where((Product p) => p.category == _selectedCategory)
            .toList();

  List<String> get categories =>
      _products.map((Product p) => p.category).toSet().toList()..sort();

  Product? findById(int id) {
    for (final Product p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> loadProducts({bool force = false}) async {
    if (_status == LoadStatus.loading) return;
    if (_status == LoadStatus.success && !force) return;

    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<Product> result = await _api.fetchTravelProducts();
      _products = List<Product>.unmodifiable(result);
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<String?> refresh() async {
    try {
      final List<Product> result = await _api.fetchTravelProducts();
      _products = List<Product>.unmodifiable(result);
      _status = LoadStatus.success;
      _errorMessage = null;
      notifyListeners();
      return null;
    } catch (e) {
      final String message = e is ApiException
          ? e.message
          : 'Something went wrong. Please try again.';
      if (_products.isEmpty) {
        _status = LoadStatus.error;
        _errorMessage = message;
        notifyListeners();
      }
      return message;
    }
  }

  Future<Product> fetchProduct(int id) async {
    final Product? cached = findById(id);
    if (cached != null) return cached;
    return _api.fetchProduct(id);
  }

  void selectCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
