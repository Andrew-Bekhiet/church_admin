import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'tree_snapshot.freezed.dart';
part 'tree_snapshot.g.dart';

@coreModel
@coreFromJson
class TreeSnapshot with _$TreeSnapshot {
  // The tree's `thirst`; with none, the thirst the tree itself carries in
  // `thirst_level` and `thirst_state`.
  static Object? _thirst(Map<dynamic, dynamic> json, String key) =>
      CoreJson.objectOrNull(json, key) ??
      {'level': json['thirst_level'], 'state': json['thirst_state']};

  @JsonKey(defaultValue: 0)
  final int stage;

  final String? shape;
  final int? shapePart;
  final int? shapeParts;
  final int? enduresDays;

  @JsonKey(defaultValue: 0)
  final int daysOnTree;

  final int? nextStageFrom;

  @JsonKey(readValue: _thirst)
  final TreeThirst thirst;

  @JsonKey(defaultValue: false)
  final bool thirsty;

  @JsonKey(defaultValue: false)
  final bool dead;

  final String? plantedOn;

  const TreeSnapshot({
    required this.stage,
    required this.daysOnTree,
    required this.thirst,
    required this.thirsty,
    required this.dead,
    this.shape,
    this.shapePart,
    this.shapeParts,
    this.enduresDays,
    this.nextStageFrom,
    this.plantedOn,
  });

  factory TreeSnapshot.fromJson(Json json) => _$TreeSnapshotFromJson(json);
}
