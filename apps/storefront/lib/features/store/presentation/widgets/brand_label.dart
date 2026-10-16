import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/features/store/presentation/models/brand_model.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class BrandLabel extends StatelessWidget {
  final BrandModel brand;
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          SizedBox.square(
            dimension: AppIconSizes.xLarge,
            child: Image.network(
              brand.logoUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.storefront_outlined,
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
            Icons.verified_rounded,
            size: iconSize,
            color: theme.colorScheme.primary,
            semanticLabel: 'Verified brand',
          ),
        ],
      ],
    );
  }
}
