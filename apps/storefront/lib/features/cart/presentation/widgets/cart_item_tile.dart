import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/store/presentation/widgets/brand_label.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;

  const CartItemTile({super.key, required this.item});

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
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _buildProductImage(context),
                const Gap(AppSpacing.sm),
                Expanded(child: _buildProductDetails(context)),
              ],
            ),
            const Gap(AppSpacing.md),
            Divider(height: 1, color: colors.outlineVariant),
            const Gap(AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Item total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _formatPrice(item.totalPriceMinor),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                _buildQuantityControls(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int priceMinor) =>
      '\$${(priceMinor / 100).toStringAsFixed(2)}';

  Widget _buildProductDetails(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = item.product;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandLabel(
          brand: product.brand,
          iconSize: AppIconSizes.xSmall,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const Gap(AppSpacing.xs),
        Text(
          product.name,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const Gap(AppSpacing.xs),
        Text(
          '${_formatPrice(product.priceMinor)} each',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildProductImage(BuildContext context) {
    final product = item.product;

    return ConstrainedBox(
      constraints: const BoxConstraints.tightFor(width: 100, height: 100),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: product.imageUrls.isEmpty
            ? _buildImagePlaceholder(context)
            : ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Image.network(
                  product.imageUrls.first,
                  fit: BoxFit.contain,
                  semanticLabel: product.name,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildImagePlaceholder(context),
                ),
              ),
      ),
    );
  }

  Widget _buildQuantityControls(BuildContext context) {
    final cubit = context.read<CartCubit>();
    final canModify = cubit.state is CartLoaded || cubit.state is CartFailure;
    final product = item.product;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final buttonStyle = IconButton.styleFrom(
      foregroundColor: colors.onSurface,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.all(AppSpacing.md),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            style: buttonStyle,
            iconSize: AppIconSizes.small,
            onPressed: canModify
                ? () => cubit.setQuantity(product.id, item.quantity - 1)
                : null,
            tooltip: item.quantity == 1
                ? 'Remove from bag'
                : 'Decrease quantity',
            icon: const Icon(Icons.remove_rounded),
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            style: buttonStyle,
            iconSize: AppIconSizes.small,
            onPressed: canModify && item.quantity < product.stockQuantity
                ? () => cubit.setQuantity(product.id, item.quantity + 1)
                : null,
            tooltip: 'Increase quantity',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) => Center(
    child: Icon(
      Icons.image_not_supported_outlined,
      size: AppIconSizes.xLarge,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
