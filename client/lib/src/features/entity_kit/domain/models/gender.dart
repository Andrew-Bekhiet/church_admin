import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';

enum Gender implements LabeledEnum {
  male,
  female,
  any;

  static Gender fromIsMale(bool? isMale) => switch (isMale) {
    true => male,
    false => female,
    null => any,
  };

  @override
  String get label => t.entityKit.gender(gender: this);

  String get groupLabel => t.entityKit.genderGroup(gender: this);

  bool? get isMale => switch (this) {
    male => true,
    female => false,
    any => null,
  };

  bool get canBeShammas => this == male;

  bool overlaps(Gender other) => this == any || other == any || this == other;
}
