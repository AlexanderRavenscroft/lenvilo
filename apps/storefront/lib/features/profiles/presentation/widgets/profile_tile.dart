import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class ProfileTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool emphasized;
  final VoidCallback? onPressed;
  final String? trailingLabel;

  const ProfileTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.emphasized = false,
    this.onPressed,
    this.trailingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tileIcon = icon;
    final tileSubtitle = subtitle;
    final tileTrailingLabel = trailingLabel;

    return Material(
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: BoxConstraints(
            minHeight: tileIcon == null
                ? AppSpacing.xxxl + AppSpacing.xs
                : AppSpacing.xxxl + AppSpacing.lg + AppSpacing.xs,
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              if (tileIcon != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    tileIcon,
                    color: colors.onPrimary,
                    size: AppIconSizes.large,
                  ),
                ),
                const Gap(AppSpacing.lg),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: emphasized ? colors.primary : colors.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 0.8,
                      ),
                    ),
                    if (tileSubtitle != null) ...[
                      const Gap(AppSpacing.xs),
                      Text(
                        tileSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Gap(AppSpacing.md),
              if (tileTrailingLabel != null)
                Text(
                  tileTrailingLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurface,
                  size: AppIconSizes.large,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
