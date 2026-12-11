/// Katalogdaki tek bir urunu temsil eden veri modeli.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.price,
    required this.currency,
    required this.image,
    required this.specs,
  });

  final int id;
  final String name;
  final String tagline;
  final String description;
  final String price;
  final String currency;
  final String image;
  final Map<String, String> specs;

  /// JSON nesnesinden [Product] uretir.
  factory Product.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawSpecs =
        (json['specs'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final Map<String, String> parsedSpecs = <String, String>{};
    rawSpecs.forEach((String key, dynamic value) {
      if (value != null) {
        parsedSpecs[key] = value.toString();
      }
    });

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      tagline: json['tagline']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: json['price']?.toString() ?? '\$0',
      currency: json['currency']?.toString() ?? 'USD',
      image: json['image']?.toString() ?? '',
      specs: Map<String, String>.unmodifiable(parsedSpecs),
    );
  }

  /// Modeli tekrar JSON formatina cevirir.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'tagline': tagline,
      'description': description,
      'price': price,
      'currency': currency,
      'image': image,
      'specs': specs,
    };
  }

  /// Fiyat metnindeki sayisal degeri dondurur (or. "$2,499" -> 2499.0).
  double get numericPrice {
    final String cleaned = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  /// Urun gorselinin yerel asset yolunu dondurur.
  String get assetPath {
    final Uri? uri = Uri.tryParse(image);
    final String fileName =
        (uri != null && uri.pathSegments.isNotEmpty) ? uri.pathSegments.last : '';
    if (fileName.isEmpty) {
      return 'assets/images/banner.png';
    }
    return 'assets/images/products/$fileName';
  }

  /// Urun adina gore filtreleme kategorisi uretir.
  String get category {
    final String lower = name.toLowerCase();
    if (lower.contains('iphone')) {
      return 'iPhone';
    }
    if (lower.contains('macbook') || lower.contains('imac')) {
      return 'Mac';
    }
    if (lower.contains('ipad')) {
      return 'iPad';
    }
    if (lower.contains('watch')) {
      return 'Watch';
    }
    if (lower.contains('airpods') || lower.contains('homepod')) {
      return 'Audio & Home';
    }
    if (lower.contains('vision')) {
      return 'Vision';
    }
    return 'Diğer';
  }
}

/// JSON yanitindaki ust metadata bilgisi.
class CatalogMeta {
  const CatalogMeta({
    required this.title,
    required this.description,
    required this.count,
  });

  final String title;
  final String description;
  final int count;

  factory CatalogMeta.fromJson(Map<String, dynamic> json) {
    return CatalogMeta(
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'title': title,
      'description': description,
      'count': count,
    };
  }
}

/// Kok JSON yanit modeli (status, meta ve urun listesi).
class CatalogResponse {
  const CatalogResponse({
    required this.status,
    required this.meta,
    required this.data,
  });

  final String status;
  final CatalogMeta meta;
  final List<Product> data;

  factory CatalogResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawList =
        (json['data'] as List<dynamic>?) ?? <dynamic>[];
    final List<Product> products = rawList
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();

    return CatalogResponse(
      status: json['status']?.toString() ?? 'unknown',
      meta: CatalogMeta.fromJson(
        (json['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      data: products,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'status': status,
      'meta': meta.toJson(),
      'data': data.map((Product item) => item.toJson()).toList(),
    };
  }
}
