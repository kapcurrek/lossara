import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Global Lossara theme, built entirely from the design token layer.
///
/// Dark mode only — there is no light theme and no theme toggle by design.
abstract final class AppTheme {
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.accentPrimary,
      secondary: AppColors.accentSecondary,
      surface: AppColors.bgPrimary,
      surfaceContainer: AppColors.surfaceCard,
      surfaceContainerHigh: AppColors.surfaceCardHover,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderDefault,
      error: AppColors.stateError,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      canvasColor: AppColors.bgPrimary,
      textTheme: _textTheme,
    );
  }

  /// Material [TextTheme] wired from the Lossara type scale so framework
  /// widgets inherit the correct token styles by default.
  static const TextTheme _textTheme = TextTheme(
    displayLarge: AppTypography.display,
    headlineMedium: AppTypography.h1,
    titleLarge: AppTypography.h2,
    bodyLarge: AppTypography.body,
    bodyMedium: AppTypography.bodySub,
    bodySmall: AppTypography.caption,
    labelSmall: AppTypography.label,
  );
}
