import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ProgramCatalog extends Equatable {
  final String id;
  final String stage;
  final String skin;
  final int version;
  final String versionId;
  final List<ProgramItemDef> items;
  final ProgramLevelsDef levels;
  final List<ProgramTreeStageDef> treeStages;
  final ProgramStreakDef streak;

  @override
  List<Object?> get props => [
    id,
    stage,
    skin,
    version,
    versionId,
    items,
    levels,
    treeStages,
    streak,
  ];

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

  factory ProgramCatalog.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawLevels = json['levels'];
    final rawStreak = json['streak'];
    final rawTree = json['tree'];
    final rawStages = rawTree is Map<String, dynamic>
        ? rawTree['stages']
        : null;

    return ProgramCatalog(
      id: json['id']?.toString() ?? '',
      stage: json['stage']?.toString() ?? 'servant',
      skin: json['skin']?.toString() ?? 'skin_servant',
      version: (json['version'] as num?)?.toInt() ?? 1,
      versionId: json['version_id']?.toString() ?? '',
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(ProgramItemDef.fromJson)
                .toList()
          : const [],
      levels: rawLevels is Map<String, dynamic>
          ? ProgramLevelsDef.fromJson(rawLevels)
          : ProgramLevelsDef.fromJson(const {}),
      treeStages: rawStages is List
          ? rawStages
                .whereType<Map<String, dynamic>>()
                .map(ProgramTreeStageDef.fromJson)
                .toList()
          : const [],
      streak: ProgramStreakDef.fromJson(
        rawStreak is Map<String, dynamic> ? rawStreak : const {},
      ),
    );
  }
}
