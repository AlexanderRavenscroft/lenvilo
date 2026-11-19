import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/cart/presentation/widgets/cart_button.dart';
import 'package:storefront/features/store/presentation/cubits/wishlist/wishlist_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/features/store/presentation/widgets/product_grid.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_message_view.dart';
import 'package:storefront/theme/app_spacing.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).wishlistLabel),
        actions: const [CartButton()],
      ),
      body: RefreshIndicator(
        onRefresh: context.read<WishlistCubit>().loadProducts,
        child: BlocBuilder<WishlistCubit, WishlistState>(
          builder: (context, state) {
            final products = state.products;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: Gap(AppSpacing.md)),
                if (state is WishlistLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state is WishlistFailure && products == null)
                  _buildMessage(
                    context,
                    StoreFailureMessageMapper.forWishlistLoad(
                      AppLocalizations.of(context),
                      state.error,
                    ),
                    canRetry: true,
                  )
                else if (products == null || products.isEmpty)
                  _buildMessage(
                    context,
                    AppLocalizations.of(context).wishlistEmpty,
                  )
                else
                  ProductGrid(products: products),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMessage(
    BuildContext context,
    String message, {
    bool canRetry = false,
  }) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: AppMessageView(
        message: message,
        onRetry: canRetry ? context.read<WishlistCubit>().loadProducts : null,
      ),
    );
  }
}
