/// The three responsive layout classes of the Lossara app shell.
///
/// Breakpoints follow the approved design system:
/// compact `<600`, medium `600–1024`, expanded `>1024` logical pixels.
/// See `.private/docs/design/design-system.md`.
enum Breakpoint {
  /// `<600px` — bottom navigation bar.
  compact,

  /// `600–1024px` — compact icon navigation rail.
  medium,

  /// `>1024px` — persistent full sidebar.
  expanded;

  /// Lower bound (exclusive of the class below) for the medium class.
  static const double _mediumMin = 600;

  /// Lower bound (exclusive of the medium class) for the expanded class.
  static const double _expandedMin = 1024;

  /// Resolves a layout class from an available [width] in logical pixels.
  static Breakpoint fromWidth(double width) {
    if (width < _mediumMin) return Breakpoint.compact;
    if (width <= _expandedMin) return Breakpoint.medium;
    return Breakpoint.expanded;
  }
}
