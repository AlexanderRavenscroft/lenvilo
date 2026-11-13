import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:storefront/theme/app_radius.dart';

abstract final class AppPaymentSheetTheme {
  static PaymentSheetAppearance fromTheme(ThemeData theme) {
    final colors = theme.colorScheme;
    final buttonColors = PaymentSheetPrimaryButtonThemeColors(
      background: colors.primary,
      text: colors.onPrimary,
      border: colors.primary,
      successBackgroundColor: colors.secondary,
      successTextColor: colors.onSecondary,
    );
    return PaymentSheetAppearance(
      colors: PaymentSheetAppearanceColors(
        primary: colors.primary,
        background: colors.surface,
        componentBackground: colors.surfaceContainerLow,
        componentBorder: colors.outlineVariant,
        componentDivider: colors.outlineVariant,
        componentText: colors.onSurface,
        primaryText: colors.onSurface,
        secondaryText: colors.onSurfaceVariant,
        placeholderText: colors.onSurfaceVariant,
        icon: colors.onSurfaceVariant,
        error: colors.error,
      ),
      shapes: const PaymentSheetShape(
        borderRadius: AppRadius.md,
        borderWidth: 1,
      ),
      primaryButton: PaymentSheetPrimaryButtonAppearance(
        colors: PaymentSheetPrimaryButtonTheme(
          light: buttonColors,
          dark: buttonColors,
        ),
      ),
    );
  }
}
