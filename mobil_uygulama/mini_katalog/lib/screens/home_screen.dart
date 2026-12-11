import 'package:flutter/material.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../routes/app_routes.dart';
import '../state/cart_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/product_image.dart';

/// Uygulamanin ana sayfasi: Banner, kategori kisayollari ve one cikan urunler.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.cartController,
  });

  final ProductRepository repository;
  final CartController cartController;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = widget.repository.loadProducts();
  }

  void _reload() {
    setState(() {
      _productsFuture = widget.repository.loadProducts(forceRefresh: true);
    });
  }

  void _openProductList({String? category}) {
    Navigator.pushNamed(
      context,
      AppRoutes.products,
      arguments: ProductListArgs(initialCategory: category),
    );
  }

  void _openProductDetail(Product product) {
    Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: ProductDetailArgs(
        product: product,
        heroTagPrefix: 'home_featured',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Icon(Icons.storefront_rounded, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Text('Mini Katalog'),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Ürünlerde Ara',
            icon: const Icon(Icons.search),
            onPressed: () => _openProductList(),
          ),
          CartIconButton(
            cartController: widget.cartController,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<Product>> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Ürün verileri yüklenirken bir hata oluştu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            );
          }

          final List<Product> products = snapshot.data ?? <Product>[];
          final List<String> categories = widget.repository
              .extractCategories(products)
              .where((String c) => c != ProductRepository.allCategory)
              .toList();
          final List<Product> featured = products.take(6).toList();

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _buildBannerCard(products.length),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  title: 'Kategoriler',
                  actionLabel: 'Tümünü Gör',
                  onAction: () => _openProductList(),
                ),
                const SizedBox(height: 12),
                _buildCategoriesList(categories),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  title: 'Öne Çıkan Ürünler',
                  actionLabel: 'Kataloğa Git',
                  onAction: () => _openProductList(),
                ),
                const SizedBox(height: 12),
                _buildFeaturedProducts(featured),
                const SizedBox(height: 24),
                _buildCatalogSummaryCard(products.length),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBannerCard(int productCount) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppTheme.cardSurface,
        border: Border.all(color: AppTheme.subtleBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 16 / 4,
            child: Image.asset(
              'assets/images/banner.png',
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? trace) {
                return Image.network(
                  'https://wantapi.com/assets/banner.png',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (BuildContext context, Object err, StackTrace? st) {
                    return Container(color: AppTheme.imagePlaceholderBg);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$productCount Ürün Hazır',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Teknoloji Kataloğunu Keşfet',
                  style: TextStyle(
                    color: AppTheme.secondaryColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'JSON simülasyonu ile ürün inceleme ve sepet deneyimi.',
                  style: TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _openProductList(),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text('Ürünleri Listele'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.secondaryColor,
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(actionLabel),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_ios, size: 13),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesList(List<String> categories) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final String category = categories[index];
          return ActionChip(
            avatar: Icon(
              _iconForCategory(category),
              size: 16,
              color: AppTheme.primaryColor,
            ),
            label: Text(category),
            onPressed: () => _openProductList(category: category),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedProducts(List<Product> featured) {
    return SizedBox(
      height: 225,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: featured.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int index) {
          final Product product = featured[index];
          return SizedBox(
            width: 165,
            child: Card(
              color: AppTheme.cardSurface,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppTheme.subtleBorder),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openProductDetail(product),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.imagePlaceholderBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Hero(
                            tag: 'home_featured_${product.id}',
                            child: ProductImage(product: product),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.price,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCatalogSummaryCard(int productCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.layers_outlined,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Tüm Kataloğu İncele',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$productCount ürünü GridView veya ListView görünümünde ara ve filtrele.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: () => _openProductList(),
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'iPhone':
        return Icons.smartphone;
      case 'Mac':
        return Icons.laptop_mac;
      case 'iPad':
        return Icons.tablet_mac;
      case 'Watch':
        return Icons.watch;
      case 'Audio & Home':
        return Icons.headphones;
      case 'Vision':
        return Icons.view_in_ar;
      default:
        return Icons.devices;
    }
  }
}
