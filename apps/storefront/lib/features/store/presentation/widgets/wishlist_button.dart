import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Product;
import 'package:storefront/features/store/presentation/cubits/wishlist/wishlist_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';

class WishlistButton extends StatelessWidget {
  final Product product;

  const WishlistButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BlocSelector<
      WishlistCubit,
      WishlistState,
      ({bool isSaved, bool isBusy, bool canRetry})
    >(
      selector: (state) => (
        isSaved: state.products?.any((item) => item.id == product.id) ?? false,
        isBusy: state is WishlistLoading || state is WishlistSaving,
        canRetry: state is WishlistFailure && state.products == null,
      ),
      builder: (context, selection) {
        final (:isSaved, :isBusy, :canRetry) = selection;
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
                        StoreFailureMessageMapper.forWishlistUpdate(
                          AppLocalizations.of(context),
                          error,
                        ),
                        type: SnackBarType.error,
                      );
                    }
                  }
                },
          isSelected: isSaved,
          tooltip: canRetry
              ? AppLocalizations.of(context).retryLoadingWishlist
              : isSaved
              ? AppLocalizations.of(context).removeFromWishlist
              : AppLocalizations.of(context).addToWishlist,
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
