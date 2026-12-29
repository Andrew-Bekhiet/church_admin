import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Where a link request stands.
@coreEnum
enum LinkRequestState {
  /// Already linked: the servant confirms or rejects it.
  provisional('provisional'),

  /// Waits for the servant before it links.
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  final String wireName;

  const LinkRequestState(this.wireName);
}
