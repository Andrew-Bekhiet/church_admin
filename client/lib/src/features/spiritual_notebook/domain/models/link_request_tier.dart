import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How well the suggested person matches what was typed.
@coreEnum
enum LinkRequestTier {
  high('high', 'تطابق قوي'),
  medium('medium', 'تطابق متوسط'),

  /// No one suggested.
  weak('weak', 'مفيش تطابق');

  final String wireName;
  final String label;

  const LinkRequestTier(this.wireName, this.label);
}
