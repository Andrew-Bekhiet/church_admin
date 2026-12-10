import 'package:collection/collection.dart';

/// Who a class's or service's rule is for (`audiences`).
enum GroupAudience {
  members('members', 'المخدومين'),
  servants('servants', 'الخدام');

  static GroupAudience? fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw);

  final String wireName;
  final String label;

  const GroupAudience(this.wireName, this.label);
}
