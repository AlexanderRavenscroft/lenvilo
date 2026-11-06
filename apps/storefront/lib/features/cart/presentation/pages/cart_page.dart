import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/presentation/cart_failure_message_mapper.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CartFailure && state.previousItems != null) {
          AppSnackBar.showSnackBar(
            context,
            CartFailureMessageMapper.forUpdate(state.error),
            type: SnackBarType.error,
            replacePrevious: true,
          );
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('My cart')),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: context.read<CartCubit>().loadItems,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: _buildSlivers(context, state),
            ),
          ),
        ),
        bottomNavigationBar: state.isEmpty
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: FilledButton(
                    onPressed: state is CartLoaded || state is CartFailure
                        ? () => context.pushNamed(AppRoute.checkout.name)
                        : null,
                    style: FilledButton.styleFrom(
                      disabledBackgroundColor: Theme.of(context)
                          .colorScheme
                          .primary,
                      disabledForegroundColor: Theme.of(context)
                          .colorScheme
                          .onPrimary,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: state is CartLoading || state is CartSaving
                          ? ConstrainedBox(
                              key: const ValueKey('loading'),
                              constraints: const BoxConstraints.tightFor(
                                width: AppIconSizes.small,
                                height: AppIconSizes.small,
                              ),
                              child: CircularProgressIndicator(
                                color: Theme.of(context).colorScheme.onPrimary,
                                strokeWidth: 2,
                                semanticsLabel: 'Loading cart',
                              ),
                            )
                          : Text(
                              'Checkout ${_formatPrice(state.totalPriceMinor)}',
                              key: const ValueKey('total'),
                            ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  List<Widget> _buildSlivers(BuildContext context, CartState state) {
    if (state is CartLoading && state.isEmpty) {
      return [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state is CartFailure && state.previousItems == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _buildLoadFailure(context, state),
        ),
      ];
    }
    if (state.isEmpty) {
      return [
        SliverFillRemaining(hasScrollBody: false, child: _buildEmpty(context)),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        sliver: SliverList.separated(
          itemCount: state.items.length,
          separatorBuilder: (context, index) => const Gap(AppSpacing.md),
          itemBuilder: (context, index) {
            final item = state.items[index];
            return CartItemTile(key: ValueKey(item.product.id), item: item);
          },
        ),
      ),
    ];
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: AppIconSizes.hero,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const Gap(AppSpacing.lg),
            Text('Your bag is empty', style: theme.textTheme.titleLarge),
            const Gap(AppSpacing.sm),
            const Text(
              'Add products to your bag to get started.',
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.xl),
            FilledButton(
              onPressed: () => context.goNamed(AppRoute.store.name),
              child: const Text('Browse products'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadFailure(BuildContext context, CartFailure state) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            CartFailureMessageMapper.forLoad(state.error),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpacing.md),
          FilledButton(
            onPressed: context.read<CartCubit>().loadItems,
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );

  String _formatPrice(int priceMinor) =>
      '\$${(priceMinor / 100).toStringAsFixed(2)}';
}
