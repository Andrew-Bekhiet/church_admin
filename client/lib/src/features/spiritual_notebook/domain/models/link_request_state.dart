import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Where a link request stands.
@coreEnum
enum LinkRequestState {
  /// Already linked: the servant confirms or rejects it.
  provisional('provisional', 'مربوط مؤقتاً'),

  /// Waits for the servant before it links.
  pending('pending', 'بانتظار الموافقة'),
  approved('approved', 'اتقبل'),
  rejected('rejected', 'اترفض');

  final String wireName;
  final String label;

  const LinkRequestState(this.wireName, this.label);
}
