import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_tree_stage_def.freezed.dart';
part 'program_tree_stage_def.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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
