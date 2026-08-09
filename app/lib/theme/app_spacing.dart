/// Central Lossara spacing tokens.
///
/// Base unit is 4 logical pixels. Widgets use these named values instead of
/// ad-hoc pixel numbers — see `.private/docs/design/design-system.md`.
abstract final class AppSpacing {
  /// 4px — icon-to-label gaps.
  static const double xs = 4;

  /// 8px — compact internal padding.
  static const double sm = 8;

  /// 16px — default card/section padding.
  static const double md = 16;

  /// 24px — section-to-section spacing.
  static const double lg = 24;

  /// 32px — screen top padding, hero spacing.
  static const double xl = 32;

  /// 48px — large hero breathing room.
  static const double xxl = 48;
}
