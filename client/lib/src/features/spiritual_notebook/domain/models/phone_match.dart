import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Whose number in Church Admin the typed phone is.
@coreEnum
enum PhoneMatch {
  self('self'),
  father('father'),
  mother('mother');

  final String wireName;

  const PhoneMatch(this.wireName);
}
