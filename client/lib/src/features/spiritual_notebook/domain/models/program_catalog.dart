import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_catalog.freezed.dart';
part 'program_catalog.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ProgramCatalog with _$ProgramCatalog {
  /// The objects in [key] of the program's `tree`.
  static Object? _inTree(Map<dynamic, dynamic> json, String key) =>
      CoreJson.objects(CoreJson.object(json, 'tree'), key);

  @JsonKey(defaultValue: '')
  final String id;

  @JsonKey(defaultValue: 'servant')
  final String stage;

  @JsonKey(defaultValue: 'skin_servant')
  final String skin;

  @JsonKey(defaultValue: 1)
  final int version;

  @JsonKey(defaultValue: '')
  final String versionId;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <ProgramItemDef>[])
  final List<ProgramItemDef> items;

  @JsonKey(readValue: CoreJson.object)
  final ProgramLevelsDef levels;

  /// The `stages` of the program's `tree`.
  @JsonKey(
    name: 'stages',
    readValue: _inTree,
    defaultValue: <ProgramTreeStageDef>[],
  )
  final List<ProgramTreeStageDef> treeStages;

  @JsonKey(readValue: CoreJson.object)
  final ProgramStreakDef streak;

  const ProgramCatalog({
    required this.id,
    required this.stage,
    required this.skin,
    required this.version,
    required this.versionId,
    required this.items,
    required this.levels,
    required this.treeStages,
    required this.streak,
  });

  factory ProgramCatalog.fromJson(Json json) => _$ProgramCatalogFromJson(json);
}
