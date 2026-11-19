import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/presentation/cart_failure_message_mapper.dart';
import 'package:storefront/features/cart/presentation/cubits/cart/cart_cubit.dart';
import 'package:storefront/features/store/domain/product.dart';
import 'package:storefront/features/store/domain/store_exception.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/features/store/presentation/widgets/brand_label.dart';
import 'package:storefront/features/store/presentation/widgets/product_image_gallery.dart';
import 'package:storefront/features/store/presentation/widgets/wishlist_button.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/formatters/money_formatter.dart';
import 'package:storefront/shared/widgets/app_message_view.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class ProductDetailsPage extends StatefulWidget {
  final int? productId;
  final Product? initialProduct;

  const ProductDetailsPage({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late Future<Product?> _productFuture;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _productFuture = _loadProduct();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product?>(
      future: _productFuture,
      initialData: widget.initialProduct,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData) {
          return _buildStatus(context);
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return _buildStatus(
            context,
            message: StoreFailureMessageMapper.forLoad(
              AppLocalizations.of(context),
              error is StoreException ? error.code : StoreExceptionCode.unknown,
            ),
          );
        }
        return _buildProduct(context, snapshot.data);
      },
    );
  }

  Future<Product?> _loadProduct() {
    final initialProduct = widget.initialProduct;
    if (initialProduct != null) return Future<Product?>.value(initialProduct);
    final id = widget.productId;
    if (id == null) return Future<Product?>.value(null);
    return context.read<StoreRepository>().getProduct(id);
  }

  Widget _buildStatus(BuildContext context, {String? message}) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).productTitle)),
      body: Center(
        child: message == null
            ? const CircularProgressIndicator()
            : SingleChildScrollView(
                child: AppMessageView(
                  message: message,
                  onRetry: () =>
                      setState(() => _productFuture = _loadProduct()),
                ),
              ),
      ),
    );
  }

  Widget _buildProduct(BuildContext context, Product? product) {
    if (product == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).productNotFound),
        ),
        body: Center(
          child: Text(AppLocalizations.of(context).productUnavailable),
        ),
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
                      tooltip: AppLocalizations.of(context).back,
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surface,
                        foregroundColor: colors.onSurface,
                      ),
                      icon: const Icon(AppIcons.back),
                    ),
                  ),
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    end: AppSpacing.sm,
                    child: WishlistButton(product: product),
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
                              AppLocalizations.of(context)
                                  .discountBadge(discount),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        Text(
                          MoneyFormatter.usd(product.priceMinor),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (product.originalPriceMinor case final originalPrice?
                            when discount != null)
                          Text(
                            MoneyFormatter.usd(originalPrice),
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
                        text: AppLocalizations.of(context).stockLabel,
                        children: [
                          TextSpan(
                            text: product.isInStock
                                ? AppLocalizations.of(context).inStock
                                : AppLocalizations.of(context).outOfStock,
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
                      AppLocalizations.of(context).productDescription,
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
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) =>
            _buildPurchaseBar(context, product, cartState),
      ),
    );
  }

  Widget _buildPurchaseBar(
    BuildContext context,
    Product product,
    CartState cartState,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final availableQuantity =
        product.stockQuantity - cartState.quantityOf(product.id);
    final isBusy = cartState is CartLoading || cartState is CartSaving;
    final canRetry =
        cartState is CartFailure && cartState.previousItems == null;
    final selectedQuantity = availableQuantity > 0
        ? _quantity.clamp(1, availableQuantity).toInt()
        : 0;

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
                    onPressed: selectedQuantity > 1
                        ? () => setState(() => _quantity = selectedQuantity - 1)
                        : null,
                    tooltip: AppLocalizations.of(context).decreaseQuantity,
                    icon: const Icon(AppIcons.remove),
                  ),
                  const Gap(AppSpacing.sm),
                  Text('$selectedQuantity', style: theme.textTheme.titleMedium),
                  const Gap(AppSpacing.sm),
                  IconButton.filledTonal(
                    onPressed: selectedQuantity < availableQuantity
                        ? () => setState(() => _quantity = selectedQuantity + 1)
                        : null,
                    tooltip: AppLocalizations.of(context).increaseQuantity,
                    icon: const Icon(AppIcons.add),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: isBusy
                    ? null
                    : canRetry
                    ? () => context.read<CartCubit>().loadItems()
                    : selectedQuantity > 0
                    ? () => _addToCart(product.id, selectedQuantity)
                    : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.lg,
                  ),
                ),
                icon: const Icon(AppIcons.cart),
                label: Text(switch (cartState) {
                  CartSaving() => AppLocalizations.of(context).addingToCart,
                  CartLoading() => AppLocalizations.of(context).loadingCart,
                  CartFailure(previousItems: null) => AppLocalizations.of(
                    context,
                  ).retryLoadingCart,
                  _ => AppLocalizations.of(context).addToBag,
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addToCart(int productId, int quantity) async {
    final cubit = context.read<CartCubit>();
    final saved = await cubit.addProduct(productId, quantity: quantity);
    if (!mounted) return;
    if (!saved) {
      final cartState = cubit.state;
      if (cartState is CartFailure) {
        AppSnackBar.showSnackBar(
          context,
          CartFailureMessageMapper.forUpdate(
            AppLocalizations.of(context),
            cartState.error,
          ),
          type: SnackBarType.error,
        );
      }
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoute.home.name);
    }
  }
}
