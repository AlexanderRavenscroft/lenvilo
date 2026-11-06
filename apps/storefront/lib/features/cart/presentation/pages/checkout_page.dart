import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/cart/presentation/widgets/checkout_item_tile.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final totalPrice = _formatPrice(state.totalPriceMinor);

        return Scaffold(
          appBar: AppBar(title: const Text('Order review')),
          body: SafeArea(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: state.isEmpty
                  ? [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmpty(context),
                      ),
                    ]
                  : [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          AppSpacing.xl,
                        ),
                        sliver: SliverList.separated(
                          itemCount: state.items.length,
                          separatorBuilder: (context, index) =>
                              const Gap(AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = state.items[index];
                            return CheckoutItemTile(
                              key: ValueKey(item.product.id),
                              item: item,
                            );
                          },
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.xl,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _PromoCodeField(),
                              const Gap(AppSpacing.xl),
                              _OrderReviewDetails(totalPrice: totalPrice),
                            ],
                          ),
                        ),
                      ),
                    ],
            ),
          ),
          bottomNavigationBar: state.isEmpty
              ? null
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: FilledButton(
                      onPressed: () {},
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text('Checkout $totalPrice'),
                    ),
                  ),
                ),
        );
      },
    );
  }

  String _formatPrice(int priceMinor) =>
      '\$${(priceMinor / 100).toStringAsFixed(2)}';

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
}

class _PromoCodeField extends StatelessWidget {
  const _PromoCodeField();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return TextField(
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Have a promo code? Enter here',
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: FilledButton.tonal(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: colors.surfaceContainer,
              foregroundColor: colors.onSurface,
              minimumSize: const Size(72, 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: const Text('Apply'),
          ),
        ),
      ),
    );
  }
}

class _OrderReviewDetails extends StatelessWidget {
  final String totalPrice;

  const _OrderReviewDetails({required this.totalPrice});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OrderSummaryRow(label: 'Subtotal', value: totalPrice),
            const Gap(AppSpacing.sm),
            const _OrderSummaryRow(label: 'Shipping fee', value: '—'),
            const Gap(AppSpacing.sm),
            const _OrderSummaryRow(label: 'Tax fee', value: '—'),
            const Gap(AppSpacing.lg),
            _OrderSummaryRow(
              label: 'Order total',
              value: totalPrice,
              emphasized: true,
            ),
            const Gap(AppSpacing.xl),
            Divider(height: 1, color: colors.outlineVariant),
            const Gap(AppSpacing.lg),
            _buildSectionHeader(context, 'Payment method'),
            const Gap(AppSpacing.sm),
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Icon(
                      Icons.credit_card_rounded,
                      size: AppIconSizes.medium,
                      color: colors.primary,
                    ),
                  ),
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: Text(
                    'Select a payment method',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.xl),
            _buildSectionHeader(context, 'Shipping address'),
            const Gap(AppSpacing.sm),
            Text(
              'Recipient name',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Gap(AppSpacing.md),
            _buildAddressLine(context, Icons.phone_outlined, 'Phone number'),
            const Gap(AppSpacing.md),
            _buildAddressLine(
              context,
              Icons.location_on_outlined,
              'Street, city, postal code',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      const Gap(AppSpacing.sm),
      TextButton(
        onPressed: () {},
        child: Text('Change', semanticsLabel: 'Change $title'),
      ),
    ],
  );

  Widget _buildAddressLine(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AppIconSizes.small,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const Gap(AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const _OrderSummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasized
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: style)),
        const Gap(AppSpacing.lg),
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}
