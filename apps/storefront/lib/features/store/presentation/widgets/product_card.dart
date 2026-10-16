import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/presentation/widgets/brand_label.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback? onFavoritePressed;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.isFavorite = false,
    this.onFavoritePressed,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final discount = product.discountPercentage;
    final imageUrls = product.imageUrls;

    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrls.isEmpty)
                    Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: AppIconSizes.xLarge,
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else
                    Image.network(
                      imageUrls.first,
                      fit: BoxFit.cover,
                      semanticLabel: product.name,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                          ? child
                          : const Center(child: CircularProgressIndicator()),
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: AppIconSizes.xLarge,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),

                  if (discount != null)
                    PositionedDirectional(
                      top: AppSpacing.sm,
                      start: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          '$discount% OFF',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (onFavoritePressed != null)
                    PositionedDirectional(
                      top: AppSpacing.xs,
                      end: AppSpacing.xs,
                      child: IconButton.filledTonal(
                        onPressed: onFavoritePressed,
                        isSelected: isFavorite,
                        style: IconButton.styleFrom(
                          backgroundColor: colors.surface,
                          foregroundColor: isFavorite
                              ? colors.primary
                              : colors.onSurface,
                        ),
                        icon: const Icon(Icons.favorite_border_rounded),
                        selectedIcon: const Icon(Icons.favorite_rounded),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Gap(AppSpacing.xs),
                    BrandLabel(
                      brand: product.brand,
                      iconSize: AppIconSizes.xSmall,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _formatPrice(product.priceMinor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (product.originalPriceMinor
                            case final originalPrice?) ...[
                          const Gap(AppSpacing.sm),
                          Flexible(
                            child: Text(
                              _formatPrice(originalPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int priceMinor) =>
      '\$${(priceMinor / 100).toStringAsFixed(2)}';
}
