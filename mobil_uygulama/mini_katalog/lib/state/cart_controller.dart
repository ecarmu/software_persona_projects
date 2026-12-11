import 'package:flutter/foundation.dart';
import '../models/product.dart';

/// Sepetteki bir urunu ve adet bilgisini tutar.
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get subtotal => product.numericPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Sepet durumunu (ekleme, cikarma, adet guncelleme) yoneten basit state sinifi.
class CartController extends ChangeNotifier {
  final Map<int, CartItem> _itemsById = <int, CartItem>{};

  List<CartItem> get items => List<CartItem>.unmodifiable(_itemsById.values);

  bool get isEmpty => _itemsById.isEmpty;

  int get totalItemCount {
    int total = 0;
    for (final CartItem item in _itemsById.values) {
      total += item.quantity;
    }
    return total;
  }

  double get totalPrice {
    double total = 0.0;
    for (final CartItem item in _itemsById.values) {
      total += item.subtotal;
    }
    return total;
  }

  int quantityOf(int productId) {
    return _itemsById[productId]?.quantity ?? 0;
  }

  void addProduct(Product product, {int quantity = 1}) {
    if (quantity <= 0) {
      return;
    }
    final CartItem? existing = _itemsById[product.id];
    if (existing != null) {
      _itemsById[product.id] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _itemsById[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void decrementProduct(int productId) {
    final CartItem? existing = _itemsById[productId];
    if (existing == null) {
      return;
    }
    if (existing.quantity <= 1) {
      _itemsById.remove(productId);
    } else {
      _itemsById[productId] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
  }

  void removeProduct(int productId) {
    if (_itemsById.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_itemsById.isEmpty) {
      return;
    }
    _itemsById.clear();
    notifyListeners();
  }

  /// Sayisal tutari "$1,299" biciminde formatlar.
  static String formatUsd(double amount) {
    final int rounded = amount.round();
    final String digits = rounded.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int fromRight = digits.length - i;
      buffer.write(digits[i]);
      if (fromRight > 1 && fromRight % 3 == 1) {
        buffer.write(',');
      }
    }
    return '\$${buffer.toString()}';
  }
}
