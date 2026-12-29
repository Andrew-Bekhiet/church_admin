import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';

@Queryable()
enum WorkStatus implements LabeledEnum {
  student('طالب'),
  employed('يعمل'),
  unemployed('لا يعمل'),
  retired('متقاعد');

  static WorkStatus byName(String value) => values.byName(value);

  @override
  final String label;

  const WorkStatus(this.label);
}
