import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';

@Queryable()
enum WorkStatus implements LabeledEnum {
  student,
  employed,
  unemployed,
  retired;

  static WorkStatus byName(String value) => values.byName(value);

  @override
  String get label => t.people.workStatus(status: this);
}
