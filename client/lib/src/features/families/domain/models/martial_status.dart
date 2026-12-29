import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';

@Queryable()
enum MartialStatus implements LabeledEnum {
  married,
  separated,
  divorced,
  widowed,
  widowedWithoutChildren,
  single;

  static MartialStatus byName(String value) => values.byName(value);

  @override
  String get label => t.families.maritalStatus(status: this);
}
