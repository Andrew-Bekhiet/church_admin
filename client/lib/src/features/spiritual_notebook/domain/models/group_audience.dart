import 'package:church_admin/church_admin.dart';

/// Who a class's or service's rule is for (`audiences`).
@coreEnum
enum GroupAudience {
  members('members', 'المخدومين'),
  servants('servants', 'الخدام');

  final String wireName;
  final String label;

  const GroupAudience(this.wireName, this.label);
}
