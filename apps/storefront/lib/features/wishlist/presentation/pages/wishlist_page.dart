import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/store/presentation/widgets/product_grid.dart';
import 'package:storefront/features/wishlist/presentation/cubits/wishlist/wishlist_cubit.dart';
import 'package:storefront/features/wishlist/presentation/wishlist_failure_message_mapper.dart';
import 'package:storefront/theme/app_spacing.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: context.read<WishlistCubit>().loadProducts,
          child: BlocBuilder<WishlistCubit, WishlistState>(
            builder: (context, state) {
              final products = switch (state) {
                WishlistLoaded(:final products) => products,
                WishlistSaving(:final products) => products,
                WishlistFailure(:final products) => products,
                WishlistLoading() => null,
              };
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
                      WishlistFailureMessageMapper.forLoad(state.error),
                      canRetry: true,
                    )
                  else if (products == null || products.isEmpty)
                    _buildMessage(
                      context,
                      'Your wishlist is empty. Tap a heart to save a product.',
                    )
                  else
                    ProductGrid(products: products),
                ],
              );
            },
          ),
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
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              if (canRetry) ...[
                const Gap(AppSpacing.md),
                TextButton(
                  onPressed: context.read<WishlistCubit>().loadProducts,
                  child: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
