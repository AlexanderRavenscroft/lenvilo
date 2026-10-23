import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/store/presentation/cubits/categories/categories_cubit.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class CategoryFilters extends StatelessWidget {
  const CategoryFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, categoriesState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlocSelector<ProductListCubit, ProductListState, int?>(
              selector: (state) => state.selectedCategoryId,
              builder: (context, selectedId) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      avatar: const Icon(Icons.apps_rounded),
                      showCheckmark: false,
                      selected: selectedId == null,
                      onSelected: (_) =>
                          context.read<ProductListCubit>().selectCategory(null),
                    ),
                    if (categoriesState is CategoriesLoaded)
                      for (final category in categoriesState.categories) ...[
                        const Gap(AppSpacing.sm),
                        ChoiceChip(
                          key: ValueKey(category.id),
                          label: Text(category.name),
                          avatar: _buildIcon(category.iconUrl),
                          showCheckmark: false,
                          selected: selectedId == category.id,
                          onSelected: (_) => context
                              .read<ProductListCubit>()
                              .selectCategory(category.id),
                        ),
                      ],
                  ],
                ),
              ),
            ),
            if (categoriesState is CategoriesInitial ||
                categoriesState is CategoriesLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: LinearProgressIndicator(),
              ),
            if (categoriesState is CategoriesFailure)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        StoreFailureMessageMapper.forCategories(
                          categoriesState.code,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<CategoriesCubit>().loadCategories(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildIcon(String? url) {
    const fallback = Icon(Icons.category_outlined, size: AppIconSizes.medium);
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      width: AppIconSizes.medium,
      height: AppIconSizes.medium,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}
