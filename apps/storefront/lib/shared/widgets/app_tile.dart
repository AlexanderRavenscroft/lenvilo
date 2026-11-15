import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class AppTile extends StatelessWidget {
  static const double _minHeight = 68;

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool emphasized;
  final VoidCallback? onPressed;
  final String? trailingLabel;
  final Widget? trailing;
  final Widget? child;

  const AppTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.emphasized = false,
    this.onPressed,
    this.trailingLabel,
    this.trailing,
    this.child,
  }) : assert(trailing == null || trailingLabel == null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tileIcon = icon;
    final tileSubtitle = subtitle;
    final tileTrailingLabel = trailingLabel;
    final tileTrailing = trailing;
    final showChevron =
        onPressed != null && child == null && tileTrailing == null;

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
          constraints: const BoxConstraints(minHeight: _minHeight),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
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
                        fill: emphasized ? 1 : 0,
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
                            color: emphasized
                                ? colors.primary
                                : colors.onSurface,
                            fontWeight: FontWeight.w700,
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
                  if (tileTrailing != null ||
                      tileTrailingLabel != null ||
                      showChevron)
                    const Gap(AppSpacing.md),
                  if (tileTrailing != null)
                    tileTrailing
                  else if (tileTrailingLabel != null)
                    Text(
                      tileTrailingLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else if (showChevron)
                    Icon(
                      AppIcons.next,
                      color: colors.onSurface,
                      size: AppIconSizes.large,
                    ),
                ],
              ),
              if (child != null) ...[const Gap(AppSpacing.md), child!],
            ],
          ),
        ),
      ),
    );
  }
}
