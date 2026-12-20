import 'package:flutter/material.dart';

import '../models/product.dart';
import '../routing/app_router.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

class CartQuantityControl extends StatelessWidget {
  const CartQuantityControl({
    super.key,
    required this.product,
    required this.state,
    this.compact = false,
  });

  final Product product;
  final AppState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final qty = state.cartQuantityOf(product.id);
    // Товар с размерами/модификаторами добавляется только через экран выбора.
    if (qty <= 0 || product.hasOptions) {
      return InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => product.hasOptions
            ? Navigator.of(
                context,
              ).pushNamed(AppRoutes.product, arguments: product)
            : state.addToCart(product),
        child: Container(
          width: compact ? 34 : 38,
          height: compact ? 34 : 38,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Icon(
            Icons.add_rounded,
            color: AppColors.primaryDark,
            size: 18,
          ),
        ),
      );
    }

    return Container(
      height: compact ? 34 : 38,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      constraints: BoxConstraints(minWidth: compact ? 76 : 84),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionIcon(
            icon: Icons.remove_rounded,
            onTap: () => state.removeFromCart(product),
          ),
          SizedBox(
            width: compact ? 20 : 24,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _ActionIcon(
            icon: Icons.add_rounded,
            onTap: () => state.addToCart(product),
          ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: SizedBox(
        width: 24,
        height: 24,
        child: Icon(icon, size: 16, color: AppColors.primaryDark),
      ),
    );
  }
}
