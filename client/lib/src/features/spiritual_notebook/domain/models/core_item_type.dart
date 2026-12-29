import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How a notebook item is marked (`type` of a day, rule or program item).
@coreEnum
enum CoreItemType {
  /// Done or not done.
  check('check'),

  /// Counts up to the item's target.
  count('count');

  final String wireName;

  const CoreItemType(this.wireName);
}
