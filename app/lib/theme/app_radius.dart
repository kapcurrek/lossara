import 'package:flutter/painting.dart';

/// Central Lossara corner-radius tokens.
///
/// Rule: nothing in the app has a 0px radius. The smallest element still uses
/// at least [radiusSm] — see `.private/docs/design/design-system.md`.
abstract final class AppRadius {
  /// 6px — tags, chips, small buttons, inputs.
  static const double sm = 6;

  /// 12px — buttons, list rows, inputs (default).
  static const double md = 12;

  /// 16px — cards (album, playlist, artist).
  static const double lg = 16;

  /// 24px — large panels, sheets, Now Playing card.
  static const double xl = 24;

  /// [BorderRadius] convenience for [sm].
  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));

  /// [BorderRadius] convenience for [md].
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));

  /// [BorderRadius] convenience for [lg].
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));

  /// [BorderRadius] convenience for [xl].
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));
}
