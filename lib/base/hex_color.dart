/// [HexColor] and [ColorToHex]: convert between `'#1364FF'`-style strings
/// and [Color]s.
library;

import 'package:flutter/painting.dart';

final RegExp _hexDigits = RegExp(r'^[0-9a-fA-F]+$');

/// Parses hex colour strings into [Color] values.
extension HexColor on String {
  /// Parses this string as a hex colour.
  ///
  /// Accepts an optional leading `#` and 3, 4, 6 or 8 hex digits — `RGB`,
  /// `ARGB`, `RRGGBB` or `AARRGGBB`. Alpha comes **first**, matching [Color]'s
  /// own `0xAARRGGBB` layout rather than the CSS `RRGGBBAA` order, and
  /// defaults to fully opaque when omitted.
  ///
  /// ```dart
  /// '#1364FF'.toColor();   // opaque blue
  /// 'F00'.toColor();       // opaque red
  /// '801364FF'.toColor();  // 50% opaque blue
  /// ```
  ///
  /// Throws a [FormatException] if this is not a valid hex colour. Use
  /// [tryToColor] to get `null` instead.
  Color toColor() {
    final color = tryToColor();
    if (color == null) {
      throw FormatException('Not a valid hex colour', this);
    }
    return color;
  }

  /// Like [toColor], but returns `null` instead of throwing.
  ///
  /// Prefer this for hex strings that come from an API, a config file or user
  /// input, where a malformed value should not crash the app.
  ///
  /// ```dart
  /// final accent = json['accent'] as String? ?? '';
  /// final color = accent.tryToColor() ?? Colors.blue;
  /// ```
  Color? tryToColor() {
    var hex = trim();
    if (hex.startsWith('#')) {
      hex = hex.substring(1);
    }
    if (!_hexDigits.hasMatch(hex)) {
      return null;
    }
    if (hex.length == 3 || hex.length == 4) {
      hex = hex.split('').map((digit) => '$digit$digit').join();
    }
    if (hex.length == 6) {
      hex = 'ff$hex';
    }
    if (hex.length != 8) {
      return null;
    }
    return Color(.parse(hex, radix: 16));
  }
}

/// Formats [Color]s as hex strings, the inverse of [HexColor.toColor].
extension ColorToHex on Color {
  /// This colour as a hex string, e.g. `'#1364FF'`.
  ///
  /// [includeAlpha] prefixes the alpha channel (`'#801364FF'`), matching the
  /// `AARRGGBB` order [HexColor.toColor] reads. It is added automatically
  /// when the colour is not fully opaque, unless [includeAlpha] is `false`.
  ///
  /// ```dart
  /// const Color(0xFF1364FF).toHex();                   // '#1364FF'
  /// const Color(0x801364FF).toHex();                   // '#801364FF'
  /// const Color(0xFF1364FF).toHex(leadingHash: false); // '1364FF'
  /// ```
  String toHex({bool leadingHash = true, bool? includeAlpha}) {
    final argb = toARGB32();
    final withAlpha = includeAlpha ?? (argb >>> 24) != 0xFF;
    final digits = withAlpha
        ? argb.toRadixString(16).padLeft(8, '0')
        : (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '${leadingHash ? '#' : ''}${digits.toUpperCase()}';
  }
}
