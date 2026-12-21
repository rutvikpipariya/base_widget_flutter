/// [SafeJson]: read loosely typed JSON values without crashing.
library;

/// Reads loosely typed JSON values, returning null instead of throwing.
///
/// Servers send `"12"` where you expected `12`, `1` where you expected
/// `true`, and `null` where you expected anything. A bare `json['id'] as int`
/// crashes on all three. These helpers convert what they sensibly can and
/// return null for the rest:
///
/// ```dart
/// factory User.fromJson(Map<String, dynamic> json) => User(
///   id: SafeJson.asInt(json['id']),
///   name: SafeJson.asString(json['name']),
///   isAdmin: SafeJson.asBool(json['is_admin']) ?? false,
///   tags: SafeJson.asList(json['tags'])?.whereType<String>().toList(),
/// );
/// ```
///
/// They are static members of one class, so they never clash with helpers
/// of the same name that your app already has.
abstract final class SafeJson {
  /// A [String] as is; a number or bool as its text; anything else null.
  static String? asString(Object? value) => switch (value) {
    final String text => text,
    num() || bool() => value.toString(),
    _ => null,
  };

  /// A [bool] as is; a number as `value != 0`; the text `true`, `false`,
  /// `1` or `0` (any case, spaces ignored) as that value; anything else null.
  static bool? asBool(Object? value) {
    switch (value) {
      case final bool flag:
        return flag;
      case final num number:
        return number != 0;
      case final String text:
        return switch (text.trim().toLowerCase()) {
          'true' || '1' => true,
          'false' || '0' => false,
          _ => null,
        };
    }
    return null;
  }

  /// A [num] as is; numeric text parsed; anything else null.
  static num? asNum(Object? value) => switch (value) {
    final num number => number,
    final String text => num.tryParse(text.trim()),
    _ => null,
  };

  /// [asNum] truncated to an [int].
  static int? asInt(Object? value) => asNum(value)?.toInt();

  /// [asNum] as a [double].
  static double? asDouble(Object? value) => asNum(value)?.toDouble();

  /// A map with string keys; other maps get their keys converted with
  /// `toString()`; anything else null.
  static Map<String, dynamic>? asMap(Object? value) => switch (value) {
    final Map<String, dynamic> map => map,
    final Map<Object?, Object?> map => map.map(
      (key, item) => MapEntry(key.toString(), item),
    ),
    _ => null,
  };

  /// A [List] as is; anything else null.
  static List<dynamic>? asList(Object? value) => value is List ? value : null;
}
