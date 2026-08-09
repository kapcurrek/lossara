/// Central Lossara motion-duration tokens.
///
/// Two layers: micro-interactions (150–200ms) and major transitions
/// (300–400ms). All motion must respect reduced-motion settings where the OS
/// exposes them. See `.private/docs/design/design-system.md`.
abstract final class AppDurations {
  // --- Layer 1: micro-interactions (150–200ms) ---

  /// 150ms — button press, hover, list-item selection.
  static const Duration micro = Duration(milliseconds: 150);

  /// 180ms — tab switch (fade + slide).
  static const Duration tab = Duration(milliseconds: 180);

  // --- Layer 2: major transitions (300–400ms) ---

  /// 300ms — album/artist navigation.
  static const Duration navigation = Duration(milliseconds: 300);

  /// 350ms — Now Playing open, first-connect flow steps.
  static const Duration sheet = Duration(milliseconds: 350);

  /// 400ms — ambient background crossfade on track change.
  static const Duration ambient = Duration(milliseconds: 400);
}
