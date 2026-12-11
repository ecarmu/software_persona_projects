import 'package:flutter/material.dart';
import 'data/product_repository.dart';
import 'models/product.dart';
import 'routes/app_routes.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/product_list_screen.dart';
import 'state/cart_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MiniKatalogApp());
}

/// Mini Katalog uygulamasinin kok widget'i.
class MiniKatalogApp extends StatefulWidget {
  const MiniKatalogApp({
    super.key,
    this.repository,
    this.cartController,
  });

  final ProductRepository? repository;
  final CartController? cartController;

  @override
  State<MiniKatalogApp> createState() => _MiniKatalogAppState();
}

class _MiniKatalogAppState extends State<MiniKatalogApp> {
  late final ProductRepository _repository;
  late final CartController _cartController;
  late final bool _ownsCartController;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProductRepository();
    _ownsCartController = widget.cartController == null;
    _cartController = widget.cartController ?? CartController();
  }

  @override
  void dispose() {
    if (_ownsCartController) {
      _cartController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Katalog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => HomeScreen(
            repository: _repository,
            cartController: _cartController,
          ),
        );

      case AppRoutes.products:
        final Object? args = settings.arguments;
        ProductListArgs? parsedArgs;
        if (args is ProductListArgs) {
          parsedArgs = args;
        } else if (args is String) {
          parsedArgs = ProductListArgs(initialCategory: args);
        }

        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => ProductListScreen(
            repository: _repository,
            cartController: _cartController,
            initialArgs: parsedArgs,
          ),
        );

      case AppRoutes.productDetail:
        final Object? args = settings.arguments;
        Product? product;
        String heroPrefix = 'product';
        if (args is ProductDetailArgs) {
          product = args.product;
          heroPrefix = args.heroTagPrefix;
        } else if (args is Product) {
          product = args;
        }

        if (product == null) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text('Hata')),
              body: const Center(
                child: Text('Ürün bilgisi bulunamadı.'),
              ),
            ),
          );
        }

        final Product selectedProduct = product;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => ProductDetailScreen(
            product: selectedProduct,
            cartController: _cartController,
            heroTagPrefix: heroPrefix,
          ),
        );

      case AppRoutes.cart:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => CartScreen(
            cartController: _cartController,
          ),
        );

      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => HomeScreen(
            repository: _repository,
            cartController: _cartController,
          ),
        );
    }
  }
}
