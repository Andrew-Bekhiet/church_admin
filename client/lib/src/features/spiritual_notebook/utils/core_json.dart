/// Lenient reads of the Core's answers for `@JsonKey(readValue:)` and
/// `@JsonKey(fromJson:)`: a value of the wrong shape reads as if the Core had
/// not sent it, so the field takes its default instead of failing the answer.
abstract final class CoreJson {
  /// The list at [key]; null when it is not a list.
  static List<dynamic>? list(Map<dynamic, dynamic> json, String key) =>
      switch (json[key]) {
        final List<dynamic> list => list,
        _ => null,
      };

  /// The objects in the list at [key], skipping anything else in it; null
  /// when it is not a list.
  static List<Map<dynamic, dynamic>>? objects(
    Map<dynamic, dynamic> json,
    String key,
  ) => list(json, key)?.whereType<Map<dynamic, dynamic>>().toList();

  /// The object at [key]; an empty one when it is not an object, so a
  /// nested model reads with its own defaults.
  static Map<dynamic, dynamic> object(Map<dynamic, dynamic> json, String key) =>
      switch (json[key]) {
        final Map<dynamic, dynamic> object => object,
        _ => const <String, dynamic>{},
      };

  /// The object at [key]; null when it is not an object, so a nested model
  /// that may be absent reads as none.
  static Map<dynamic, dynamic>? objectOrNull(
    Map<dynamic, dynamic> json,
    String key,
  ) => switch (json[key]) {
    final Map<dynamic, dynamic> object => object,
    _ => null,
  };

  /// A time in ISO 8601; null when it is not one.
  static DateTime? time(Object? raw) => switch (raw) {
    final String text => DateTime.tryParse(text),
    _ => null,
  };
}
