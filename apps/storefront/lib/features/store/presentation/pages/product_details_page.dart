import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/store/presentation/models/product_model.dart';
import 'package:storefront/features/store/presentation/widgets/brand_label.dart';
import 'package:storefront/features/store/presentation/widgets/product_image_gallery.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class ProductDetailsPage extends StatefulWidget {
  final ProductModel? product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  bool _isFavorite = false;
  int _quantity = 0;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product not found')),
        body: const Center(child: Text('This product is unavailable.')),
      );
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final discount = product.discountPercentage;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  ProductImageGallery(
                    imageUrls: product.imageUrls,
                    productName: product.name,
                  ),
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    start: AppSpacing.sm,
                    child: IconButton.filledTonal(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.goNamed(AppRoute.home.name);
                        }
                      },
                      tooltip: 'Back',
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surface,
                        foregroundColor: colors.onSurface,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    end: AppSpacing.sm,
                    child: IconButton.filledTonal(
                      onPressed: () =>
                          setState(() => _isFavorite = !_isFavorite),
                      isSelected: _isFavorite,
                      tooltip: _isFavorite
                          ? 'Remove from favorites'
                          : 'Favorite product',
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surface,
                        foregroundColor: _isFavorite
                            ? colors.primary
                            : colors.onSurface,
                      ),
                      icon: const Icon(Icons.favorite_border_rounded),
                      selectedIcon: const Icon(Icons.favorite_rounded),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (discount != null)
                          Container(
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
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        Text(
                          _formatPrice(product.price),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (product.originalPrice case final originalPrice?)
                          Text(
                            _formatPrice(originalPrice),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    const Gap(AppSpacing.md),
                    Text(product.name, style: theme.textTheme.titleLarge),
                    const Gap(AppSpacing.md),
                    Text.rich(
                      TextSpan(
                        text: 'Stock: ',
                        children: [
                          TextSpan(
                            text: product.isInStock
                                ? 'In stock'
                                : 'Out of stock',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: product.isInStock
                                  ? colors.secondary
                                  : colors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(AppSpacing.md),
                    BrandLabel(
                      brand: product.brand,
                      iconSize: AppIconSizes.small,
                      showLogo: true,
                      style: theme.textTheme.titleSmall,
                    ),
                    const Gap(AppSpacing.md),
                    Text(
                      'Description',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Gap(AppSpacing.xs),
                    Text(
                      product.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildPurchaseBar(context, product),
    );
  }

  Widget _buildPurchaseBar(BuildContext context, ProductModel product) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.filledTonal(
                    onPressed: _quantity > 0
                        ? () => setState(() => _quantity--)
                        : null,
                    tooltip: 'Decrease quantity',
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const Gap(AppSpacing.sm),
                  Text('$_quantity', style: theme.textTheme.titleMedium),
                  const Gap(AppSpacing.sm),
                  IconButton.filledTonal(
                    onPressed: product.isInStock
                        ? () => setState(() => _quantity++)
                        : null,
                    tooltip: 'Increase quantity',
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: product.isInStock && _quantity > 0
                    ? () => context.pop()
                    : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.lg,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Add to bag'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPrice(double price) => '\$${price.toStringAsFixed(2)}';
}
