import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/features/store/presentation/widgets/product_grid.dart';
import 'package:storefront/shared/widgets/slideshow.dart';
import 'package:storefront/theme/app_spacing.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductListCubit>(
      create: (context) =>
          ProductListCubit(storeRepository: context.read<StoreRepository>())
            ..loadLatestProducts(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Home',
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        foregroundColor: theme.colorScheme.onSurface,
        backgroundColor: theme.colorScheme.surface,
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () =>
              context.read<ProductListCubit>().loadLatestProducts(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: Slideshow(
                  height: 180,
                  slides: [
                    SlideshowSlide(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1441986300917-64674bd600d8?auto=format&fit=crop&w=1200&q=80',
                      ),
                      title: 'Discover your next favorite',
                      description: 'Fresh finds and everyday essentials, all in one place.',
                    ),
                    SlideshowSlide(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1200&q=80',
                      ),
                      title: 'Step into something new',
                      description:
                          'Find a fresh pair for wherever the day takes you.',
                    ),
                    SlideshowSlide(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1200&q=80',
                      ),
                      title: 'Make every day sound better',
                      description: 'Turn up your favorite playlists with our latest picks.',
                    ),
                    SlideshowSlide(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=1200&q=80',
                      ),
                      title: 'A little detail, a big difference',
                      description: 'Finish your look with timeless everyday accessories.',
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Latest Products',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.goNamed(AppRoute.store.name),
                        child: const Text('View all'),
                      ),
                    ],
                  ),
                ),
              ),
              BlocBuilder<ProductListCubit, ProductListState>(
                builder: (context, state) {
                  if (state is ProductListInitial ||
                      state is ProductListLoading) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (state is ProductListFailure) {
                    return _buildProductsMessage(
                      context,
                      StoreFailureMessageMapper.forLoad(state.code),
                      canRetry: true,
                    );
                  }

                  final products = (state as ProductListLoaded).products;
                  if (products.isEmpty) {
                    return _buildProductsMessage(
                      context,
                      'No products available yet.',
                    );
                  }

                  return ProductGrid(products: products);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsMessage(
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
                      context.read<ProductListCubit>().loadLatestProducts(),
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
