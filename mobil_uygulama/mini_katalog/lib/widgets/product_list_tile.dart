import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'product_image.dart';

/// ListView gorunumunde Card ve ListTile yapisini gosteren urun satiri widget'i.
class ProductListTile extends StatelessWidget {
  const ProductListTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    this.quantityInCart = 0,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final int quantityInCart;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.cardSurface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.subtleBorder),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          width: 60,
          height: 60,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppTheme.imagePlaceholderBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ProductImage(product: product),
        ),
        title: Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppTheme.secondaryColor,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                product.tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.mutedText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                product.price,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: 'Sepete Ekle',
          onPressed: onAddToCart,
          icon: Badge.count(
            count: quantityInCart,
            isLabelVisible: quantityInCart > 0,
            child: const Icon(
              Icons.add_shopping_cart,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
