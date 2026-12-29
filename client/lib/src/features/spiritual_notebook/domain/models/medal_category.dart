import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// What a medal rewards (medal_def's `category`), in the order «أوسمتي»
/// lists them.
@coreEnum
enum MedalCategory {
  streak('streak'),
  completeDays('complete_days'),
  tree('tree'),
  fruits('fruits'),
  level('level'),

  /// A category the Core added after this app: its medals still show.
  other('');

  final String wireName;

  const MedalCategory(this.wireName);
}
