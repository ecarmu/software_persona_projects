import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

/// Urun gorselini yerel asset dosyasindan yukler; hata durumunda yedek gosterir.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
  });

  final Product product;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      product.assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
        if (product.image.isNotEmpty) {
          return Image.network(
            product.image,
            width: width,
            height: height,
            fit: fit,
            errorBuilder:
                (BuildContext context, Object err, StackTrace? trace) {
              return _buildFallbackIcon();
            },
          );
        }
        return _buildFallbackIcon();
      },
    );
  }

  Widget _buildFallbackIcon() {
    return Container(
      width: width,
      height: height,
      color: AppTheme.imagePlaceholderBg,
      alignment: Alignment.center,
      child: const Icon(
        Icons.devices_other,
        size: 36,
        color: AppTheme.mutedText,
      ),
    );
  }
}
