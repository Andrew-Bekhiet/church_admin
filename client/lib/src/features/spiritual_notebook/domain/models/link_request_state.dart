import 'package:collection/collection.dart';

/// Where a link request stands (church-admin.md §A9).
enum LinkRequestState {
  /// Already linked: the servant confirms or rejects it.
  provisional('provisional', 'مربوط مؤقتاً'),

  /// Waits for the servant before it links.
  pending('pending', 'بانتظار الموافقة'),
  approved('approved', 'اتقبل'),
  rejected('rejected', 'اترفض');

  static LinkRequestState fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? pending;

  final String wireName;
  final String label;

  const LinkRequestState(this.wireName, this.label);
}
