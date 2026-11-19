import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/store/presentation/widgets/brand_label.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/formatters/money_formatter.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;
  final ValueChanged<int>? onQuantityChanged;

  const CartItemTile({super.key, required this.item, this.onQuantityChanged});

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
                      AppLocalizations.of(context).itemTotal,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      MoneyFormatter.usd(item.totalPriceMinor),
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

  Widget _buildProductImage(BuildContext context) {
    final product = item.product;
    final imageUrl = product.imageUrls.firstOrNull;
    final placeholder = Center(
      child: Icon(
        AppIcons.imageUnavailable,
        size: AppIconSizes.large,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );

    return SizedBox.square(
      dimension: 100,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: imageUrl == null
            ? placeholder
            : ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  semanticLabel: product.name,
                  errorBuilder: (_, _, _) => placeholder,
                ),
              ),
      ),
    );
  }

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
          AppLocalizations.of(context)
              .unitPrice(MoneyFormatter.usd(product.priceMinor)),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityControls(BuildContext context) {
    final onChanged = onQuantityChanged;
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
            onPressed: onChanged == null
                ? null
                : () => onChanged(item.quantity - 1),
            tooltip: item.quantity == 1
                ? AppLocalizations.of(context).removeFromCart
                : AppLocalizations.of(context).decreaseQuantity,
            icon: const Icon(AppIcons.remove),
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
            onPressed:
                onChanged != null && item.quantity < product.stockQuantity
                ? () => onChanged(item.quantity + 1)
                : null,
            tooltip: AppLocalizations.of(context).increaseQuantity,
            icon: const Icon(AppIcons.add),
          ),
        ],
      ),
    );
  }
}
