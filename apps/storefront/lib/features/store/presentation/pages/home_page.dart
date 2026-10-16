import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/features/store/presentation/products_catalog.dart';
import 'package:storefront/features/store/presentation/widgets/product_card.dart';
import 'package:storefront/shared/widgets/slideshow.dart';
import 'package:storefront/theme/app_spacing.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Set<String> _favoriteProductIds = {};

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
        child: CustomScrollView(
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
                    description:
                        'Finish your look with timeless everyday accessories.',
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
                        'Popular Products',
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
            SliverPadding(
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
                itemCount: productsCatalog.length,
                itemBuilder: (context, index) {
                  final product = productsCatalog[index];
                  return ProductCard(
                    key: ValueKey(product.id),
                    product: product,
                    onTap: () => context.pushNamed(
                      AppRoute.productDetails.name,
                      pathParameters: {'productId': product.id},
                    ),
                    isFavorite: _favoriteProductIds.contains(product.id),
                    onFavoritePressed: () => _toggleFavorite(product.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleFavorite(String productId) {
    setState(() {
      if (!_favoriteProductIds.remove(productId)) {
        _favoriteProductIds.add(productId);
      }
    });
  }
}
