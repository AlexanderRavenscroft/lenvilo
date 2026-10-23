import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/store/presentation/cubits/product_list/product_list_cubit.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class StoreAppBar extends StatefulWidget implements PreferredSizeWidget {
  static const double _controlHeight = 52;

  const StoreAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(_controlHeight);

	@override
	State<StoreAppBar> createState() => _StoreAppBarState();
}

class _StoreAppBarState extends State<StoreAppBar> {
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

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      toolbarHeight: widget.preferredSize.height,
      titleSpacing: AppSpacing.lg,
      title: Row(
        children: [
          Expanded(
            child: Container(
							height: StoreAppBar._controlHeight,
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
          const Gap(AppSpacing.sm),
          IconButton(
            onPressed: () {},
            tooltip: 'Cart',
            style: IconButton.styleFrom(
              fixedSize: const Size.square(StoreAppBar._controlHeight),
              backgroundColor: colors.surfaceContainer,
              foregroundColor: colors.primary,
              side: BorderSide(color: colors.outlineVariant),
              shape: RoundedRectangleBorder(borderRadius: borderRadius),
            ),
            icon: const Icon(
              Icons.shopping_cart_outlined,
              size: AppIconSizes.medium,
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
}
