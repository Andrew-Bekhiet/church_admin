import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Where a link request came from.
@coreEnum
enum LinkRequestSource {
  /// What the guardian typed.
  join('join'),

  /// The guardian accepted a sibling suggestion.
  sibling('sibling'),

  /// A profile the person wrote from the class link.
  written('written');

  final String wireName;

  const LinkRequestSource(this.wireName);
}
