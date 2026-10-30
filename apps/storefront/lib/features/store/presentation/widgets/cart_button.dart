import 'package:flutter/material.dart';
import 'package:storefront/theme/app_icons.dart';

class CartButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CartButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      color: Theme.of(context).colorScheme.onSurface,
      icon: const Icon(Icons.shopping_bag_outlined, size: AppIconSizes.medium),
    );
  }
}
