import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_levels_def.freezed.dart';
part 'program_levels_def.g.dart';

@coreModel
@coreFromJson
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

    return t.notebook.level(level: level.inArabicDigits);
  }
}
