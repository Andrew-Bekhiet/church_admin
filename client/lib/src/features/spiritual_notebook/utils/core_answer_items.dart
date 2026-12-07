/// The list a Core answer carries in `items`.
extension CoreAnswerItems on Map<String, dynamic>? {
  /// Each object in `items`, read by [fromJson]; none when `items` is not a
  /// list, and anything in it that is not an object is skipped.
  List<T> itemsOf<T>(T Function(Map<String, dynamic> json) fromJson) =>
      switch (this?['items']) {
        final List<dynamic> items =>
          items.whereType<Map<String, dynamic>>().map(fromJson).toList(),
        _ => [],
      };
}
