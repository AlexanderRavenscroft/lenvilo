import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/cart/domain/cart_item.dart';
import 'package:storefront/features/store/presentation/widgets/brand_label.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CheckoutItemTile extends StatelessWidget {
  final CartItem item;

  const CheckoutItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = item.product;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints.tightFor(width: 80, height: 80),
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
          ),
        ),
        const Gap(AppSpacing.sm),
        Expanded(
          child: Column(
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            '×${item.quantity}',
            semanticsLabel: 'Quantity: ${item.quantity}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) => Center(
    child: Icon(
      Icons.image_not_supported_outlined,
      size: AppIconSizes.large,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
