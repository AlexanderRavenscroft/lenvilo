import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/theme/app_icons.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CartCubit, CartState, int>(
      selector: (state) => state.totalQuantity,
      builder: (context, quantity) => IconButton(
        onPressed: () => context.pushNamed(AppRoute.cart.name),
        color: Theme.of(context).colorScheme.onSurface,
        icon: Badge.count(
          count: quantity,
          isLabelVisible: quantity > 0,
          child: const Icon(
            Icons.shopping_bag_outlined,
            size: AppIconSizes.medium,
          ),
        ),
      ),
    );
  }
}
