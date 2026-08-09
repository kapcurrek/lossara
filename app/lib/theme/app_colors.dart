import 'package:flutter/painting.dart';

/// Core Lossara color tokens used by the app shell.
///
/// Only the subset required by the current placeholder screen is defined
/// here. The full palette lives in the design system and will be added as
/// real screens need it.
abstract final class AppColors {
  /// Background primary — graphite black.
  static const Color bgPrimary = Color(0xFF0B0B0D);

  /// Primary text — near-white.
  static const Color textPrimary = Color(0xFFF5F5F7);

  /// Secondary text — muted gray.
  static const Color textSecondary = Color(0xFFA0A0AA);

  /// Accent primary — signal red. Declared for the theme; kept off the
  /// placeholder screen so it never dominates.
  static const Color accentPrimary = Color(0xFFE63946);
}
