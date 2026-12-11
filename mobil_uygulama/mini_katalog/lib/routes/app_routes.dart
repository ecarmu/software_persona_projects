import '../models/product.dart';

/// Uygulama ici Named Route sabitleri.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String products = '/products';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
}

/// Urun listesi sayfasina geciste kullanilan Route Arguments modeli.
class ProductListArgs {
  const ProductListArgs({
    this.initialCategory,
    this.initialQuery,
  });

  final String? initialCategory;
  final String? initialQuery;
}

/// Urun detay sayfasina geciste kullanilan Route Arguments modeli.
class ProductDetailArgs {
  const ProductDetailArgs({
    required this.product,
    this.heroTagPrefix = 'product',
  });

  final Product product;
  final String heroTagPrefix;
}
