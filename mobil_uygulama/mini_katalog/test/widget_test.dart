import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/data/product_repository.dart';
import 'package:mini_katalog/main.dart';
import 'package:mini_katalog/models/product.dart';
import 'package:mini_katalog/state/cart_controller.dart';

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository(this._items);

  final List<Product> _items;

  @override
  Future<List<Product>> loadProducts({bool forceRefresh = false}) async {
    return _items;
  }
}

void main() {
  const Product sampleIphone = Product(
    id: 1,
    name: 'iPhone 15 Pro',
    tagline: 'Titanium. So strong. So light. So Pro.',
    description: 'Aerospace-grade titanium design with A17 Pro chip.',
    price: '\$999',
    currency: 'USD',
    image: 'https://wantapi.com/assets/images/iphone.png',
    specs: <String, String>{
      'chip': 'A17 Pro',
      'material': 'Titanium',
    },
  );

  const Product sampleMac = Product(
    id: 6,
    name: 'MacBook Pro 16"',
    tagline: 'Mind-blowing. Head-turning.',
    description: 'Powered by M3 Max chip for extreme performance.',
    price: '\$2,499',
    currency: 'USD',
    image: 'https://wantapi.com/assets/images/macbook.png',
    specs: <String, String>{
      'chip': 'M3 Max',
      'battery': '22 hrs',
    },
  );

  group('Product model & repository tests', () {
    test('fromJson ve toJson dogru calisir', () {
      final Map<String, dynamic> raw = <String, dynamic>{
        'id': 1,
        'name': 'iPhone 15 Pro',
        'tagline': 'Titanium.',
        'description': 'Pro phone',
        'price': '\$1,099',
        'currency': 'USD',
        'image': 'https://wantapi.com/assets/images/iphone.png',
        'specs': <String, dynamic>{'chip': 'A17 Pro'},
      };

      final Product product = Product.fromJson(raw);
      expect(product.id, 1);
      expect(product.name, 'iPhone 15 Pro');
      expect(product.numericPrice, 1099.0);
      expect(product.assetPath, 'assets/images/products/iphone.png');
      expect(product.category, 'iPhone');
      expect(product.specs['chip'], 'A17 Pro');

      final Map<String, dynamic> serialized = product.toJson();
      expect(serialized['id'], 1);
      expect(serialized['name'], 'iPhone 15 Pro');
    });

    test('filterProducts kategori ve arama filtresini uygular', () {
      final ProductRepository repo = ProductRepository();
      final List<Product> products = <Product>[sampleIphone, sampleMac];

      final List<Product> onlyMac = repo.filterProducts(
        products: products,
        query: '',
        category: 'Mac',
      );
      expect(onlyMac.length, 1);
      expect(onlyMac.first.id, 6);

      final List<Product> bySpec = repo.filterProducts(
        products: products,
        query: 'A17 Pro',
        category: ProductRepository.allCategory,
      );
      expect(bySpec.length, 1);
      expect(bySpec.first.id, 1);
    });
  });

  group('CartController tests', () {
    test('urun ekleme, azaltma, silme ve toplam hesaplama', () {
      final CartController cart = CartController();
      expect(cart.isEmpty, isTrue);

      cart.addProduct(sampleIphone);
      cart.addProduct(sampleMac, quantity: 2);

      expect(cart.totalItemCount, 3);
      expect(cart.quantityOf(1), 1);
      expect(cart.quantityOf(6), 2);
      expect(cart.totalPrice, 999.0 + 2 * 2499.0);
      expect(CartController.formatUsd(cart.totalPrice), '\$5,997');

      cart.decrementProduct(1);
      expect(cart.quantityOf(1), 0);
      expect(cart.totalItemCount, 2);

      cart.clear();
      expect(cart.isEmpty, isTrue);
    });
  });

  group('MiniKatalogApp widget navigation tests', () {
    testWidgets('Ana sayfadan urun listesine, detaya ve sepete gecis', (
      WidgetTester tester,
    ) async {
      final _FakeProductRepository repo = _FakeProductRepository(
        <Product>[sampleIphone, sampleMac],
      );
      final CartController cart = CartController();

      await tester.pumpWidget(
        MiniKatalogApp(
          repository: repo,
          cartController: cart,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mini Katalog'), findsOneWidget);
      expect(find.text('Ürünleri Listele'), findsOneWidget);

      await tester.tap(find.text('Ürünleri Listele'));
      await tester.pumpAndSettle();

      expect(find.text('Ürün Kataloğu'), findsOneWidget);
      expect(find.text('iPhone 15 Pro'), findsOneWidget);
      expect(find.text('MacBook Pro 16"'), findsOneWidget);

      await tester.tap(find.text('iPhone 15 Pro'));
      await tester.pumpAndSettle();

      expect(find.text('Teknik Özellikler'), findsOneWidget);
      expect(find.text('A17 Pro'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_shopping_cart));
      await tester.pumpAndSettle();

      expect(cart.totalItemCount, 1);

      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Sepetim (1)'), findsOneWidget);
      expect(find.text('\$999'), findsWidgets);
    });
  });
}
