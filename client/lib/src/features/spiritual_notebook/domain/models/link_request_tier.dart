import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How well the suggested person matches what was typed.
@coreEnum
enum LinkRequestTier {
  high('high'),
  medium('medium'),

  /// No one suggested.
  weak('weak');

  final String wireName;

  const LinkRequestTier(this.wireName);
}
