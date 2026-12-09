import 'package:material_ui/material_ui.dart';

import '../assets/app_assets.dart';
import 'app_colors.dart';
import 'app_radii.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final dark = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      primaryContainer: AppColors.primaryMuted,
      onPrimaryContainer: AppColors.textPrimary,
      secondary: AppColors.primary,
      onSecondary: AppColors.background,
      secondaryContainer: AppColors.primaryMuted,
      onSecondaryContainer: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.textMuted,
      outlineVariant: AppColors.divider,
      error: AppColors.loss,
      onError: AppColors.background,
    ),
    fontFamily: AppAssets.interFamily,
    textTheme: AppTypography.textTheme,
    scaffoldBackgroundColor: AppColors.background,
    dividerColor: AppColors.divider,
    appBarTheme: const AppBarThemeData(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryMuted,
      iconTheme: WidgetStateProperty.fromMap({
        WidgetState.selected: IconThemeData(color: AppColors.primary),
        WidgetState.any: IconThemeData(color: AppColors.textSecondary),
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.control),
      ),
    ),
  );
}
