import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class StoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double _controlHeight = 52;

  const StoreAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(_controlHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final borderRadius = BorderRadius.circular(AppRadius.md);

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      toolbarHeight: preferredSize.height,
      titleSpacing: AppSpacing.lg,
      title: Row(
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: _controlHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: borderRadius,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: colors.primary,
                    size: AppIconSizes.medium,
                  ),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Search products',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Gap(AppSpacing.sm),
          IconButton(
            onPressed: () {},
            tooltip: 'Cart',
            style: IconButton.styleFrom(
              fixedSize: const Size.square(_controlHeight),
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
}
