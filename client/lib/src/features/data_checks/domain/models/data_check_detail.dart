import 'package:church_admin/src/features/data_checks/domain/models/data_check_group.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_rule.dart';
import 'package:json_annotation/json_annotation.dart';

part 'data_check_detail.g.dart';

@JsonSerializable()
class DataCheckDetail {
  @JsonKey(unknownEnumValue: DataCheckGroup.other)
  final DataCheckGroup group;

  @JsonKey(unknownEnumValue: DataCheckRule.unknown)
  final DataCheckRule check;

  final bool passed;

  const DataCheckDetail({
    required this.group,
    required this.check,
    required this.passed,
  });

  factory DataCheckDetail.fromJson(Map<String, Object?> json) =>
      _$DataCheckDetailFromJson(json);

  Map<String, dynamic> toJson() => _$DataCheckDetailToJson(this);
}
