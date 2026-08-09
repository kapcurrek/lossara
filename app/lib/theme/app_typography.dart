import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Central Lossara typography tokens.
///
/// One font family for the entire app — Elms Sans, bundled and registered in
/// `pubspec.yaml`. The named styles below map 1:1 to the design system type
/// scale. See `.private/docs/design/design-system.md`.
abstract final class AppTypography {
  /// Global font family. Single source of truth for the Elms Sans family name.
  static const String fontFamily = 'ElmsSans';

  /// Tabular (monospaced) figures, required for durations, bitrate and
  /// timestamps so numbers do not shift width as they change.
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// 32/700 — artist/album hero titles (detail screens only).
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 24/700 — screen titles.
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 18/600 — section headers.
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// 15/500 — track titles, primary content.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  /// 13/400 — artist/album subtitle, metadata.
  static const TextStyle bodySub = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// 12/400 — timestamps, quality tags. Uses tabular figures.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: _tabular,
  );

  /// 11/600 — uppercase tab/section labels with tracking.
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    color: AppColors.textMuted,
  );
}
