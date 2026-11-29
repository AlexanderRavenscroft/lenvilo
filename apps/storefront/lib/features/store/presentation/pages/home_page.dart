import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show HomeBanner;
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/cart/presentation/widgets/cart_button.dart';
import 'package:storefront/features/settings/presentation/cubits/settings/settings_cubit.dart';
import 'package:storefront/features/store/domain/store_repository.dart';
import 'package:storefront/features/store/presentation/cubits/home_banners/home_banners_cubit.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/features/store/presentation/widgets/product_grid.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_message_view.dart';
import 'package:storefront/shared/widgets/slideshow.dart';
import 'package:storefront/theme/app_spacing.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductListCubit>(
          create: (context) =>
              ProductListCubit(storeRepository: context.read<StoreRepository>())
                ..loadLatestProducts(),
        ),
        BlocProvider<HomeBannersCubit>(
          create: (context) =>
              HomeBannersCubit(storeRepository: context.read<StoreRepository>())
                ..loadBanners(),
        ),
      ],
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
        title: Text(AppLocalizations.of(context).homeLabel),
        actions: const [CartButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<ProductListCubit>().loadLatestProducts(),
            context.read<HomeBannersCubit>().loadBanners(),
          ]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: _HomeBanners()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).latestProducts,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.goNamed(AppRoute.store.name),
                      child: Text(AppLocalizations.of(context).viewAll),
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
                    StoreFailureMessageMapper.forLoad(
                      AppLocalizations.of(context),
                      state.code,
                    ),
                    canRetry: true,
                  );
                }

                final products = (state as ProductListLoaded).products;
                if (products.isEmpty) {
                  return _buildProductsMessage(
                    context,
                    AppLocalizations.of(context).noProducts,
                  );
                }

                return ProductGrid(products: products);
              },
            ),
          ],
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
      child: AppMessageView(
        message: message,
        onRetry: canRetry
            ? () => context.read<ProductListCubit>().loadLatestProducts()
            : null,
      ),
    );
  }
}

class _HomeBanners extends StatelessWidget {
  const _HomeBanners();

  @override
  Widget build(BuildContext context) {
    final autoplayBanners = context.select(
      (SettingsCubit cubit) => cubit.state.settings.autoplayBanners,
    );

    return BlocBuilder<HomeBannersCubit, HomeBannersState>(
      builder: (context, state) {
        if (state is HomeBannersInitial || state is HomeBannersLoading) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is HomeBannersFailure) {
          return AppMessageView(
            message: StoreFailureMessageMapper.forBanners(
              AppLocalizations.of(context),
              state.code,
            ),
            onRetry: () => context.read<HomeBannersCubit>().loadBanners(),
          );
        }

        final banners = (state as HomeBannersLoaded).banners;
        return Slideshow<HomeBanner>(
          slides: banners,
          autoPlay: autoplayBanners,
          titleBuilder: (banner) => banner.title,
          descriptionBuilder: (banner) => banner.description,
          imageBuilder: (banner) => NetworkImage(banner.imageUrl),
        );
      },
    );
  }
}
