import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/presentation/cubits/wishlist/wishlist_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';

class WishlistButton extends StatelessWidget {
  final Product product;

  const WishlistButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BlocSelector<WishlistCubit, WishlistState, (bool, bool, bool)>(
      selector: (state) {
        final products = switch (state) {
          WishlistLoaded(:final products) => products,
          WishlistSaving(:final products) => products,
          WishlistFailure(:final products) => products ?? const <Product>[],
          WishlistLoading() => const <Product>[],
        };
        return (
          products.any((item) => item.id == product.id),
          state is WishlistLoading || state is WishlistSaving,
          state is WishlistFailure && state.products == null,
        );
      },
      builder: (context, selection) {
        final (isSaved, isBusy, canRetry) = selection;
        return IconButton.filledTonal(
          onPressed: isBusy
              ? null
              : () async {
                  final cubit = context.read<WishlistCubit>();
                  if (canRetry) {
                    await cubit.loadProducts();
                  } else {
                    final error = await cubit.toggleProduct(product);
                    if (error != null && context.mounted) {
                      AppSnackBar.showSnackBar(
                        context,
                        StoreFailureMessageMapper.forWishlistUpdate(error),
                        type: SnackBarType.error,
                        replacePrevious: true,
                      );
                    }
                  }
                },
          isSelected: isSaved,
          tooltip: canRetry
              ? 'Retry loading wishlist'
              : isSaved
              ? 'Remove from wishlist'
              : 'Add to wishlist',
          style: IconButton.styleFrom(
            backgroundColor: colors.surface,
            foregroundColor: isSaved ? colors.primary : colors.onSurface,
            disabledBackgroundColor: colors.surface,
            disabledForegroundColor: isSaved
                ? colors.primary
                : colors.onSurface,
          ),
          icon: const Icon(AppIcons.wishlist, fill: 0),
          selectedIcon: const Icon(AppIcons.wishlist, fill: 1),
        );
      },
    );
  }
}
