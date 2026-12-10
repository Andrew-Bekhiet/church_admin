import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_levels_def.freezed.dart';
part 'program_levels_def.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ProgramLevelsDef with _$ProgramLevelsDef {
  @JsonKey(defaultValue: 8)
  final int count;

  @JsonKey(defaultValue: 3)
  final int partsPerLevel;

  @JsonKey(defaultValue: 120)
  final int daysPerPart;

  @JsonKey(readValue: CoreJson.list, defaultValue: <String>[])
  final List<String> names;

  const ProgramLevelsDef({
    required this.count,
    required this.partsPerLevel,
    required this.daysPerPart,
    required this.names,
  });

  factory ProgramLevelsDef.fromJson(Json json) =>
      _$ProgramLevelsDefFromJson(json);

  String nameForLevel(int level) {
    final index = level - 1;
    if (index >= 0 && index < names.length) return names[index];

    return 'المستوى ${level.inArabicDigits}';
  }
}
