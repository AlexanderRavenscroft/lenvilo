import 'package:flutter/material.dart';
import 'package:storefront/theme/app_colors.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

abstract final class AppTheme {
  static const ColorScheme _lightColors = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    secondary: AppColors.lightSecondary,
    onSecondary: AppColors.lightOnSecondary,
    surface: AppColors.lightSurface,
    surfaceContainer: AppColors.lightSurfaceContainer,
    surfaceContainerLow: AppColors.lightSurfaceContainerLow,
    onSurface: AppColors.lightOnSurface,
    onSurfaceVariant: AppColors.lightOnSurfaceVariant,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightOutlineVariant,
    error: AppColors.lightError,
    onError: AppColors.lightOnError,
  );

  static const ColorScheme _darkColors = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    surface: AppColors.darkSurface,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    onSurface: AppColors.darkOnSurface,
    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,
    error: AppColors.darkError,
    onError: AppColors.darkOnError,
  );

  static final ThemeData lightTheme = _buildTheme(_lightColors);

  static final ThemeData darkTheme = _buildTheme(_darkColors);

  static ThemeData _buildTheme(ColorScheme colors) {
    final theme = ThemeData(colorScheme: colors);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return theme.copyWith(
      appBarTheme: AppBarThemeData(
        foregroundColor: colors.onSurface,
        backgroundColor: colors.surface,
        titleTextStyle: theme.textTheme.titleSmall?.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        actionsPadding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        selectedTileColor: colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      iconTheme: theme.iconTheme.copyWith(
        size: AppIconSizes.medium,
        fill: 0,
        weight: 400,
        grade: 0,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(iconSize: AppIconSizes.medium),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.back),
        closeButtonIconBuilder: (_) => const Icon(AppIcons.close),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.all(AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainer,
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          padding: const EdgeInsets.all(AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          foregroundColor: colors.onSurface,
          selectedBackgroundColor: colors.primary,
          selectedForegroundColor: colors.onPrimary,
        ),
      ),
    );
  }
}
