import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_spacing.dart';

class AppMessageView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final EdgeInsetsGeometry padding;
  final bool filledRetryButton;

  const AppMessageView({
    super.key,
    required this.message,
    this.onRetry,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.filledRetryButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;

    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (retry != null) ...[
              const Gap(AppSpacing.md),
              if (filledRetryButton)
                FilledButton(
                  onPressed: retry,
                  child: Text(AppLocalizations.of(context).retry),
                )
              else
                TextButton(
                  onPressed: retry,
                  child: Text(AppLocalizations.of(context).retry),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
