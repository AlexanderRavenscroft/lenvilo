import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

enum SnackBarType { error, info }

abstract final class AppSnackBar {
  static CancelFunc? _cancelSnackBar;

  static void showSnackBar(
    BuildContext context,
    String message, {
    int durationSec = 3,
    SnackBarType type = SnackBarType.info,
    bool replacePrevious = false,
  }) {
    if (_cancelSnackBar != null && !replacePrevious) return;

    final snackBar = _create(context: context, message: message, type: type);
    _cancelSnackBar?.call();

    late final CancelFunc cancelSnackBar;
    cancelSnackBar = BotToast.showCustomNotification(
      toastBuilder: (_) => snackBar,
      align: Alignment.topCenter,
      useSafeArea: true,
      enableSlideOff: false,
      crossPage: true,
      onlyOne: false,
      duration: Duration(seconds: durationSec),
      animationDuration: const Duration(milliseconds: 400),
      animationReverseDuration: const Duration(milliseconds: 300),

      onClose: () {
        if (_cancelSnackBar == cancelSnackBar) {
          _cancelSnackBar = null;
        }
      },
    );
    _cancelSnackBar = cancelSnackBar;
  }

  static Widget _create({
    required BuildContext context,
    required String message,
    SnackBarType type = SnackBarType.info,
  }) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final showIcon = textScale < 1.4;
    final theme = Theme.of(context);
    final style = _getStyle(context, type);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Material(
          color: style.backgroundColor,
          elevation: theme.snackBarTheme.elevation ?? 6,
          shape:
              theme.snackBarTheme.shape ??
              const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.xs)),
              ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                if (showIcon) ...[
                  Icon(
                    style.icon,
                    color: style.foregroundColor,
                    size: AppIconSizes.medium,
                  ),
                  const Gap(AppSpacing.lg),
                ],
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: style.foregroundColor,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static ({IconData icon, Color backgroundColor, Color foregroundColor})
  _getStyle(BuildContext context, SnackBarType type) {
    final scheme = Theme.of(context).colorScheme;
    switch (type) {
      case SnackBarType.info:
        return (
          icon: Icons.info_outline,
          backgroundColor: scheme.secondary,
          foregroundColor: scheme.onSecondary,
        );
      case SnackBarType.error:
        return (
          icon: Icons.error_outline,
          backgroundColor: scheme.error,
          foregroundColor: scheme.onError,
        );
    }
  }
}
