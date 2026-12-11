import 'package:flutter/material.dart';
import '../routes/app_routes.dart';
import '../state/cart_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/product_image.dart';

/// Sepet icerigini gosteren ve siparis simulasyonu yapan ekran.
class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.cartController,
  });

  final CartController cartController;

  void _confirmCheckout(BuildContext context) {
    final int itemCount = cartController.totalItemCount;
    final String total = CartController.formatUsd(cartController.totalPrice);

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Sipariş Simülasyonu'),
          content: Text(
            '$itemCount adet ürün için toplam $total tutarındaki demo siparişiniz onaylansın mı?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () {
                cartController.clear();
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Demo siparişiniz başarıyla tamamlandı! Sepet temizlendi.',
                    ),
                  ),
                );
              },
              child: const Text('Onayla'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: cartController,
      builder: (BuildContext context, Widget? child) {
        final List<CartItem> items = cartController.items;

        return Scaffold(
          appBar: AppBar(
            title: Text('Sepetim (${cartController.totalItemCount})'),
            actions: <Widget>[
              if (!cartController.isEmpty)
                TextButton.icon(
                  onPressed: cartController.clear,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Temizle'),
                ),
            ],
          ),
          body: items.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (BuildContext context, int index) {
                    final CartItem item = items[index];
                    return Card(
                      color: AppTheme.cardSurface,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: AppTheme.subtleBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 68,
                              height: 68,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.imagePlaceholderBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ProductImage(product: item.product),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: AppTheme.secondaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Birim: ${item.product.price}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    CartController.formatUsd(item.subtotal),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                IconButton(
                                  tooltip: 'Ürünü Kaldır',
                                  onPressed: () => cartController.removeProduct(
                                    item.product.id,
                                  ),
                                  icon: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: AppTheme.mutedText,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    _QuantityStepButton(
                                      icon: Icons.remove,
                                      onTap: () =>
                                          cartController.decrementProduct(
                                        item.product.id,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    _QuantityStepButton(
                                      icon: Icons.add,
                                      onTap: () => cartController.addProduct(
                                        item.product,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          bottomNavigationBar: items.isEmpty
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppTheme.cardSurface,
                      border: Border(
                        top: BorderSide(color: AppTheme.subtleBorder),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Toplam (${cartController.totalItemCount} ürün)',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.mutedText,
                              ),
                            ),
                            Text(
                              CartController.formatUsd(
                                cartController.totalPrice,
                              ),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.secondaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _confirmCheckout(context),
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Siparişi Tamamla (Simülasyon)'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 52,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sepetiniz şu an boş',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Katalogdan beğendiğiniz ürünleri sepete ekleyebilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(context, AppRoutes.products);
              },
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Ürünlere Göz At'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityStepButton extends StatelessWidget {
  const _QuantityStepButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppTheme.imagePlaceholderBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.subtleBorder),
        ),
        child: Icon(icon, size: 16, color: AppTheme.secondaryColor),
      ),
    );
  }
}
