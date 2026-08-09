import 'package:flutter/painting.dart';

/// Central Lossara elevation tokens — shadows and restrained accent glow.
///
/// Accent glow is reserved for the Play/Pause button, the currently playing
/// cover and clearly marked selected/active elements. Never applied to static
/// list rows or default cards. See `.private/docs/design/design-system.md`.
abstract final class AppElevation {
  /// Standard elevation for cards and sheets.
  static const List<BoxShadow> standard = [
    BoxShadow(
      color: Color(0x66000000), // black @ 40%
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Accent glow for the Play/Pause button and active slider thumb.
  static const List<BoxShadow> accentGlow = [
    BoxShadow(
      color: Color(0x73E63946), // accent primary @ 45%
      blurRadius: 24,
    ),
  ];

  /// Cover glow for the currently playing album art.
  ///
  /// A helper rather than a constant because the glow color is derived from the
  /// dominant color of the current cover at runtime.
  static List<BoxShadow> coverGlow(Color dominantCoverColor) => [
    BoxShadow(
      color: dominantCoverColor.withValues(alpha: 0.35),
      blurRadius: 40,
    ),
  ];
}
