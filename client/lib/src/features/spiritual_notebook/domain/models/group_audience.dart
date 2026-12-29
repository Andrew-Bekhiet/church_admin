import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Who a class's or service's rule is for (`audiences`).
@coreEnum
enum GroupAudience {
  members('members', 'المخدومين'),
  servants('servants', 'الخدام');

  final String wireName;
  final String label;

  const GroupAudience(this.wireName, this.label);
}
