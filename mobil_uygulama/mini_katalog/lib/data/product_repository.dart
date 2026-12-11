import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/product.dart';

/// Yerel JSON dosyasindan urun verilerini okuyan ve filtreleyen veri katmani.
class ProductRepository {
  ProductRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String defaultAssetPath = 'assets/data/products.json';
  static const String allCategory = 'Tümü';

  final AssetBundle _bundle;
  List<Product>? _cachedProducts;

  /// JSON dosyasindan urunleri asenkron olarak yukler.
  Future<List<Product>> loadProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedProducts != null) {
      return _cachedProducts!;
    }

    final String jsonString = await _bundle.loadString(defaultAssetPath);
    final Map<String, dynamic> decoded =
        jsonDecode(jsonString) as Map<String, dynamic>;
    final CatalogResponse response = CatalogResponse.fromJson(decoded);
    _cachedProducts = List<Product>.unmodifiable(response.data);
    return _cachedProducts!;
  }

  /// Urun listesi icindeki benzersiz kategorileri sirali sekilde dondurur.
  List<String> extractCategories(List<Product> products) {
    final Set<String> seen = <String>{allCategory};
    for (final Product product in products) {
      seen.add(product.category);
    }
    return seen.toList();
  }

  /// Arama sorgusu ve secili kategoriye gore urunleri filtreler.
  List<Product> filterProducts({
    required List<Product> products,
    required String query,
    required String category,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();

    return products.where((Product product) {
      final bool matchesCategory =
          category == allCategory || product.category == category;
      if (!matchesCategory) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      final bool matchesText =
          product.name.toLowerCase().contains(normalizedQuery) ||
          product.tagline.toLowerCase().contains(normalizedQuery) ||
          product.description.toLowerCase().contains(normalizedQuery) ||
          product.category.toLowerCase().contains(normalizedQuery);

      final bool matchesSpecs = product.specs.values.any(
        (String value) => value.toLowerCase().contains(normalizedQuery),
      );

      return matchesText || matchesSpecs;
    }).toList();
  }
}
