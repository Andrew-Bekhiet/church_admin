import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_tree_stage_def.freezed.dart';
part 'program_tree_stage_def.g.dart';

@coreModel
@coreFromJson
class ProgramTreeStageDef with _$ProgramTreeStageDef {
  @JsonKey(defaultValue: 1)
  final int stage;

  @JsonKey(defaultValue: 'seed')
  final String name;

  @JsonKey(defaultValue: 1)
  final int part;

  @JsonKey(defaultValue: 1)
  final int parts;

  @JsonKey(defaultValue: 1)
  final int fromCompleteDays;

  @JsonKey(defaultValue: 7)
  final int enduresDays;

  const ProgramTreeStageDef({
    required this.stage,
    required this.name,
    required this.part,
    required this.parts,
    required this.fromCompleteDays,
    required this.enduresDays,
  });

  factory ProgramTreeStageDef.fromJson(Json json) =>
      _$ProgramTreeStageDefFromJson(json);
}
