import 'package:flutter/material.dart';
import '../state/cart_controller.dart';
import '../theme/app_theme.dart';

/// AppBar uzerinde sepet ikonunu ve anlik urun sayisi rozetini gosterir.
class CartIconButton extends StatelessWidget {
  const CartIconButton({
    super.key,
    required this.cartController,
    required this.onPressed,
  });

  final CartController cartController;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: cartController,
      builder: (BuildContext context, Widget? child) {
        final int count = cartController.totalItemCount;
        return IconButton(
          tooltip: 'Sepet ($count)',
          onPressed: onPressed,
          icon: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              const Icon(Icons.shopping_bag_outlined),
              if (count > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 18),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
