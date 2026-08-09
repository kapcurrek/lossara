import 'package:flutter/painting.dart';

/// Central Lossara color tokens.
///
/// Every color in the app UI comes from this file. Widgets must not use
/// arbitrary hexadecimal colors — see `.private/docs/design/design-system.md`.
/// Dark mode only: there is no light palette by design.
abstract final class AppColors {
  // --- Backgrounds ---

  /// Background primary — graphite black. App scaffold background.
  static const Color bgPrimary = Color(0xFF0B0B0D);

  /// Background elevated — elevated graphite. Panels, sheets, nav.
  static const Color bgElevated = Color(0xFF15151A);

  // --- Surfaces ---

  /// Surface / card. Album, playlist and artist cards.
  static const Color surfaceCard = Color(0xFF1C1C22);

  /// Surface hover / pressed.
  static const Color surfaceCardHover = Color(0xFF24242B);

  // --- Borders ---

  /// Default subtle border. Card separation, inactive progress track.
  static const Color borderDefault = Color(0xFF2A2A31);

  // --- Text hierarchy ---

  /// Primary text — near-white.
  static const Color textPrimary = Color(0xFFF5F5F7);

  /// Secondary text — muted gray. Anything not the primary focus of a row.
  static const Color textSecondary = Color(0xFFA0A0AA);

  /// Muted text / labels.
  static const Color textMuted = Color(0xFF6C6C76);

  // --- Accent ---

  /// Accent primary — signal red. Active nav, selected state.
  static const Color accentPrimary = Color(0xFFE63946);

  /// Accent secondary — hot pink shift. Gradient end.
  static const Color accentSecondary = Color(0xFFFF3D77);

  /// Accent gradient — red → pink glow.
  ///
  /// Used only for the Play/Pause fill, active slider fill and glow shadows.
  /// Never a full-screen or full-card background.
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentPrimary, accentSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // --- Semantic state ---

  /// Destructive / error red.
  static const Color stateError = Color(0xFFFF5C5C);

  /// Success / confirm green.
  static const Color stateSuccess = Color(0xFF3DDC84);
}
