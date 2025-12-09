import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/product.dart';

class ProductsProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String _error = '';

  List<Product> get products => [..._products];
  bool get isLoading => _isLoading;
  String get error => _error;

  List<String> get categories {
    final categorySet = <String>{};
    for (var product in _products) {
      categorySet.add(product.category);
    }
    return categorySet.toList();
  }

  List<Product> getProductsByCategory(String category) {
    return _products.where((p) => p.category == category).toList();
  }

  Product? findById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> fetchProducts() async {
    if (_products.isNotEmpty) return; // Avoid refetching

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('https://fakestoreapi.com/products'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _products = data.map((item) => Product.fromJson(item)).toList();
        _error = '';
      } else {
        _error = 'Failed to load products. Status: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Network error. Please check your connection.';
      debugPrint('Error fetching products: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshProducts() async {
    _products = [];
    await fetchProducts();
  }
}
