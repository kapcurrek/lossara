import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Global Lossara theme. Dark mode only - there is no light theme and no
/// theme toggle by design.
abstract final class AppTheme {
  /// Global font family, registered in `pubspec.yaml`.
  static const String _fontFamily = 'ElmsSans';

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.accentPrimary,
      surface: AppColors.bgPrimary,
      onSurface: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      fontFamily: _fontFamily,
      scaffoldBackgroundColor: AppColors.bgPrimary,
    );
  }
}
