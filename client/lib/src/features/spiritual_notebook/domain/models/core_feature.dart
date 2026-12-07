import 'package:collection/collection.dart';

/// A feature the Core can switch off (church-admin.md §A15); a profile's
/// `features` lists the ones on.
enum CoreFeature {
  notebook('notebook'),
  library('library');

  /// Null for a feature this version does not know.
  static CoreFeature? tryParse(String? raw) =>
      values.firstWhereOrNull((feature) => feature.wireName == raw);

  final String wireName;

  const CoreFeature(this.wireName);
}
