import 'package:flutter/material.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../routes/app_routes.dart';
import '../state/cart_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/product_card.dart';
import '../widgets/product_list_tile.dart';

/// Urun listeleme, arama, kategori filtreleme ve Grid/List gorunumu sayfasi.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.repository,
    required this.cartController,
    this.initialArgs,
  });

  final ProductRepository repository;
  final CartController cartController;
  final ProductListArgs? initialArgs;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final TextEditingController _searchController;
  late Future<List<Product>> _productsFuture;
  late String _selectedCategory;
  String _searchQuery = '';
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        widget.initialArgs?.initialCategory ?? ProductRepository.allCategory;
    _searchQuery = widget.initialArgs?.initialQuery ?? '';
    _searchController = TextEditingController(text: _searchQuery);
    _productsFuture = widget.repository.loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = ProductRepository.allCategory;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _addProductToCart(Product product) {
    widget.cartController.addProduct(product);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${product.name} sepete eklendi.'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Sepet',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
        ),
      ),
    );
  }

  void _openDetail(Product product) {
    Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: ProductDetailArgs(
        product: product,
        heroTagPrefix: 'catalog_list',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün Kataloğu'),
        actions: <Widget>[
          IconButton(
            tooltip: _isGridView ? 'Liste Görünümü' : 'Izgara Görünümü',
            icon: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
          CartIconButton(
            cartController: widget.cartController,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              Navigator.pushNamed(context, AppRoutes.cart);
            },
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
                      Icons.warning_amber_rounded,
                      size: 48,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    const Text('Ürünler yüklenemedi.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _productsFuture =
                              widget.repository.loadProducts(forceRefresh: true);
                        });
                      },
                      child: const Text('Yenile'),
                    ),
                  ],
                ),
              ),
            );
          }

          final List<Product> allProducts = snapshot.data ?? <Product>[];
          final List<String> categories =
              widget.repository.extractCategories(allProducts);
          final List<Product> filteredProducts =
              widget.repository.filterProducts(
            products: allProducts,
            query: _searchQuery,
            category: _selectedCategory,
          );

          return Column(
            children: <Widget>[
              _buildFilterHeader(
                categories: categories,
                resultCount: filteredProducts.length,
              ),
              Expanded(
                child: filteredProducts.isEmpty
                    ? _buildEmptyState()
                    : AnimatedBuilder(
                        animation: widget.cartController,
                        builder: (BuildContext context, Widget? child) {
                          return _isGridView
                              ? _buildGridView(filteredProducts)
                              : _buildListView(filteredProducts);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterHeader({
    required List<String> categories,
    required int resultCount,
  }) {
    return Container(
      color: AppTheme.cardSurface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _searchController,
            onChanged: (String value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Ürün, çip veya özellik ara...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.mutedText),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Temizle',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final String category = categories[index];
                final bool isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '$resultCount ürün listeleniyor',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedText,
                ),
              ),
              if (_selectedCategory != ProductRepository.allCategory ||
                  _searchQuery.isNotEmpty)
                GestureDetector(
                  onTap: _resetFilters,
                  child: const Text(
                    'Filtreleri Temizle',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(List<Product> products) {
    final double width = MediaQuery.of(context).size.width;
    final int crossAxisCount = width >= 900 ? 4 : (width >= 600 ? 3 : 2);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.70,
      ),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        return ProductCard(
          product: product,
          heroTagPrefix: 'catalog_list',
          quantityInCart: widget.cartController.quantityOf(product.id),
          onTap: () => _openDetail(product),
          onAddToCart: () => _addProductToCart(product),
        );
      },
    );
  }

  Widget _buildListView(List<Product> products) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        return ProductListTile(
          product: product,
          quantityInCart: widget.cartController.quantityOf(product.id),
          onTap: () => _openDetail(product),
          onAddToCart: () => _addProductToCart(product),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.search_off_rounded,
              size: 56,
              color: AppTheme.mutedText,
            ),
            const SizedBox(height: 12),
            const Text(
              'Aramanızla eşleşen ürün bulunamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Farklı bir anahtar kelime veya kategori deneyebilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Tüm Ürünleri Göster'),
            ),
          ],
        ),
      ),
    );
  }
}
