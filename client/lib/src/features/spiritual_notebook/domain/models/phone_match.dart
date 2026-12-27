import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Whose number in Church Admin the typed phone is.
@coreEnum
enum PhoneMatch {
  self('self', 'رقمه هو'),
  father('father', 'رقم الأب'),
  mother('mother', 'رقم الأم');

  final String wireName;
  final String label;

  const PhoneMatch(this.wireName, this.label);
}
