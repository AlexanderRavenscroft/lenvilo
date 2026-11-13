import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/cart/presentation/widgets/cart_button.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/features/store/presentation/cubits/categories/categories_cubit.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/features/store/presentation/widgets/category_filters.dart';
import 'package:storefront/features/store/presentation/widgets/product_grid.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CategoriesCubit>(
          create: (context) =>
              CategoriesCubit(storeRepository: context.read<StoreRepository>()),
        ),
        BlocProvider<ProductListCubit>(
          create: (context) =>
              ProductListCubit(storeRepository: context.read<StoreRepository>())
                ..loadProducts(),
        ),
      ],
      child: const _StoreView(),
    );
  }
}

class _StoreView extends StatefulWidget {
  const _StoreView();

  @override
  State<_StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends State<_StoreView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final borderRadius = BorderRadius.circular(AppRadius.md);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: 0,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: borderRadius,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _searchProducts,
              onSubmitted: (_) =>
                  context.read<ProductListCubit>().loadProducts(),
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyLarge,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                hintText: 'Search products',
                filled: false,
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.primary,
                  size: AppIconSizes.medium,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          _searchProducts('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
        ),
        actions: const [CartButton()],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CategoryFilters(),
          ),
          const Gap(AppSpacing.lg),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  context.read<CategoriesCubit>().loadCategories(),
                  context.read<ProductListCubit>().loadProducts(),
                ]);
              },
              child: BlocBuilder<ProductListCubit, ProductListState>(
                builder: (context, state) => CustomScrollView(
                  key: ValueKey((state.selectedCategoryId, state.searchQuery)),
                  slivers: [_buildProducts(context, state)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _searchProducts(String value) {
    context.read<ProductListCubit>().searchProducts(value);
    setState(() {});
  }

  Widget _buildProducts(BuildContext context, ProductListState state) {
    if (state is ProductListInitial || state is ProductListLoading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state is ProductListFailure) {
      return _buildMessage(
        context,
        StoreFailureMessageMapper.forLoad(state.code),
        canRetry: true,
      );
    }
    final products = (state as ProductListLoaded).products;
    if (products.isEmpty) {
      return _buildMessage(
        context,
        state.searchQuery.isNotEmpty
            ? 'No products match your search.'
            : state.selectedCategoryId == null
            ? 'No products available yet.'
            : 'No products in this category yet.',
      );
    }
    return ProductGrid(products: products);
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
                  onPressed: () =>
                      context.read<ProductListCubit>().loadProducts(),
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
