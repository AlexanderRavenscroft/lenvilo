import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class OAuthLoginButton extends StatelessWidget {
  final String providerName;
  final Widget icon;
  final VoidCallback? onPressed;

  const OAuthLoginButton({
    super.key,
    required this.providerName,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: AppIconSizes.medium,
            child: Center(child: icon),
          ),
          const Gap(AppSpacing.md),
          Flexible(
            child: Text(
              AppLocalizations.of(context).continueWithProvider(providerName),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
