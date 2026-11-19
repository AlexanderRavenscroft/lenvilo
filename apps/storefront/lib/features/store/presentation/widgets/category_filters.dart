import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:storefront/features/store/presentation/cubits/categories/categories_cubit.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/features/store/presentation/store_failure_message_mapper.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class CategoryFilters extends StatelessWidget {
  const CategoryFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, categoriesState) {
        final categoryIds = <int?>[
          null,
          if (categoriesState is CategoriesLoaded)
            for (final category in categoriesState.categories) category.id,
        ];
        final selectedIndex = categoryIds.indexOf(
          context.read<ProductListCubit>().state.selectedCategoryId,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTabController(
              key: ValueKey(categoryIds.join(',')),
              length: categoryIds.length,
              initialIndex: selectedIndex < 0 ? 0 : selectedIndex,
              child: BlocListener<ProductListCubit, ProductListState>(
                listenWhen: (previous, current) =>
                    previous.selectedCategoryId != current.selectedCategoryId,
                listener: (context, state) {
                  final index = categoryIds.indexOf(state.selectedCategoryId);
                  DefaultTabController.of(context)
                      .animateTo(index < 0 ? 0 : index);
                },
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: colors.primary,
                  unselectedLabelColor: colors.onSurfaceVariant,
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  labelPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  indicatorColor: colors.primary,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: colors.outlineVariant,
                  splashBorderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: (index) => context
                      .read<ProductListCubit>()
                      .selectCategory(categoryIds[index]),
                  tabs: [
                    Tab(text: AppLocalizations.of(context).allCategories),
                    if (categoriesState is CategoriesLoaded)
                      for (final category in categoriesState.categories)
                        Tab(key: ValueKey(category.id), text: category.name),
                  ],
                ),
              ),
            ),
            if (categoriesState is CategoriesFailure)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      StoreFailureMessageMapper.forCategories(
                        AppLocalizations.of(context),
                        categoriesState.code,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        context.read<CategoriesCubit>().loadCategories(),
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
