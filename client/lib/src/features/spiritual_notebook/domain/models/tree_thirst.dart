import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'tree_thirst.freezed.dart';
part 'tree_thirst.g.dart';

@coreModel
@coreFromJson
class TreeThirst with _$TreeThirst {
  @JsonKey(defaultValue: 0)
  final int level;

  /// A state this version does not know reads as no tree.
  @JsonKey(
    defaultValue: TreeThirstState.none,
    unknownEnumValue: TreeThirstState.none,
  )
  final TreeThirstState state;

  final int? hours;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? since;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? diesAt;

  const TreeThirst({
    required this.level,
    required this.state,
    this.hours,
    this.since,
    this.diesAt,
  });

  factory TreeThirst.fromJson(Json json) => _$TreeThirstFromJson(json);
}
