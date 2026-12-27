import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'medal_condition.freezed.dart';
part 'medal_condition.g.dart';

/// What earns a locked medal (`condition`): reaching [atLeast] of what its
/// [type] counts.
@coreModel
@coreFromJson
class MedalCondition with _$MedalCondition {
  /// Null when [json] is not an object.
  static MedalCondition? tryFromJson(Object? json) => switch (json) {
    final Map<dynamic, dynamic> object => _$MedalConditionFromJson(object),
    _ => null,
  };

  /// Null for a type this app does not know.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final MedalConditionType? type;

  @JsonKey(defaultValue: 0)
  final int atLeast;

  /// What earns it, in words; null for a type this app does not know.
  String? get description => type?.earnedBy(atLeast);

  const MedalCondition({required this.type, required this.atLeast});
}
