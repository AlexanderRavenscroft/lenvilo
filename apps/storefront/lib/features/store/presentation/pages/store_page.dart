import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/features/store/presentation/cubits/categories/categories_cubit.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/features/store/presentation/widgets/category_filters.dart';
import 'package:storefront/features/store/presentation/widgets/product_card.dart';
import 'package:storefront/features/store/presentation/widgets/store_app_bar.dart';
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
          create: (context) => ProductListCubit(
            storeRepository: context.read<StoreRepository>(),
            limit: 30,
          ),
        ),
      ],
      child: const _StoreView(),
    );
  }
}

class _StoreView extends StatelessWidget {
  const _StoreView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const StoreAppBar(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const Gap(AppSpacing.xs),
            const CategoryFilters(),
            const Gap(AppSpacing.xs),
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
										key: ValueKey((
											state.selectedCategoryId,
											state.searchQuery,
										)),
										keyboardDismissBehavior:
											ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [_buildProducts(context, state)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.lg,
          childAspectRatio: 0.6,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            key: ValueKey(product.id),
            product: product,
            onTap: () => context.pushNamed(
              AppRoute.productDetails.name,
              extra: product,
              pathParameters: {'productId': product.id.toString()},
            ),
          );
        },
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
