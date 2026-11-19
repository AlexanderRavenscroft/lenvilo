import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        foregroundDecoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 1,
            ),
          ),
        ),
        child: BottomAppBar(
          height: 72,
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              _buildDestination(
                context,
                index: 0,
                label: AppLocalizations.of(context).homeLabel,
                icon: AppIcons.home,
              ),
              _buildDestination(
                context,
                index: 1,
                label: AppLocalizations.of(context).storeTabLabel,
                icon: AppIcons.store,
              ),
              _buildDestination(
                context,
                index: 2,
                label: AppLocalizations.of(context).wishlistLabel,
                icon: AppIcons.wishlist,
              ),
              _buildDestination(
                context,
                index: 3,
                label: AppLocalizations.of(context).profileTabLabel,
                icon: AppIcons.profile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestination(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isSelected = navigationShell.currentIndex == index;
    final theme = Theme.of(context);
    final iconColor = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final textColor = isSelected
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: InkWell(
          onTap: () =>
              navigationShell.goBranch(index, initialLocation: isSelected),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                fill: isSelected ? 1 : 0,
                size: AppIconSizes.medium,
                color: iconColor,
              ),
              const Gap(AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
