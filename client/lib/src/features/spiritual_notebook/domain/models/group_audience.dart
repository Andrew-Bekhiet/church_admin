import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Who a class's or service's rule is for (`audiences`).
@coreEnum
enum GroupAudience {
  members('members'),
  servants('servants');

  final String wireName;

  const GroupAudience(this.wireName);
}
