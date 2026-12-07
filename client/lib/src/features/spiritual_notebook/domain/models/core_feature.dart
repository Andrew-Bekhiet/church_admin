import 'package:collection/collection.dart';

/// A feature the Core can switch off for a church, a stage or a service; a
/// profile's `features` lists the ones on for it, and the Core refuses a call
/// to one that is off.
enum CoreFeature {
  notebook('notebook'),
  library('library');

  /// Null for a feature this version does not know.
  static CoreFeature? tryParse(String? raw) =>
      values.firstWhereOrNull((feature) => feature.wireName == raw);

  final String wireName;

  const CoreFeature(this.wireName);
}
