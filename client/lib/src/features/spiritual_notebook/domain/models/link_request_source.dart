import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Where a link request came from.
@coreEnum
enum LinkRequestSource {
  /// What the guardian typed.
  join('join', 'بيانات مكتوبة'),

  /// The guardian accepted a sibling suggestion.
  sibling('sibling', 'أخ أو أخت'),

  /// A profile the person wrote from the class link.
  written('written', 'سجّل من لينك الفصل');

  final String wireName;
  final String label;

  const LinkRequestSource(this.wireName, this.label);
}
