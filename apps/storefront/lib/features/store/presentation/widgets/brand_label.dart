import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Brand;
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class BrandLabel extends StatelessWidget {
  final Brand brand;
  final bool showLogo;
  final TextStyle? style;
  final double iconSize;

  const BrandLabel({
    super.key,
    required this.brand,
    this.showLogo = false,
    this.style,
    this.iconSize = AppIconSizes.small,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logoUrl = brand.logoUrl;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          SizedBox.square(
            dimension: AppIconSizes.xLarge,
            child: logoUrl == null || logoUrl.isEmpty
                ? Icon(
                    AppIcons.store,
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                : Image.network(
                    logoUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      AppIcons.store,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
          const Gap(AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            brand.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style ?? theme.textTheme.labelMedium,
          ),
        ),
        if (brand.isVerified) ...[
          const Gap(AppSpacing.xs),
          Icon(
            AppIcons.verified,
            fill: 1,
            size: iconSize,
            color: theme.colorScheme.primary,
            semanticLabel: AppLocalizations.of(context).verifiedBrand,
          ),
        ],
      ],
    );
  }
}
