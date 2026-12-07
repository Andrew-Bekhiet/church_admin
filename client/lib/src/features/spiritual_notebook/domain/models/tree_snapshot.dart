import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class TreeSnapshot extends Equatable {
  final int stage;
  final String? shape;
  final int? shapePart;
  final int? shapeParts;
  final int? enduresDays;
  final int daysOnTree;
  final int? nextStageFrom;
  final TreeThirst thirst;
  final bool thirsty;
  final bool dead;
  final String? plantedOn;

  @override
  List<Object?> get props => [
    stage,
    shape,
    shapePart,
    shapeParts,
    enduresDays,
    daysOnTree,
    nextStageFrom,
    thirst,
    thirsty,
    dead,
    plantedOn,
  ];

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

  factory TreeSnapshot.fromJson(Map<String, dynamic> json) {
    final rawThirst = json['thirst'];
    final thirst = rawThirst is Map<String, dynamic>
        ? TreeThirst.fromJson(rawThirst)
        : TreeThirst(
            level: (json['thirst_level'] as num?)?.toInt() ?? 0,
            state: TreeThirstState.fromWire(json['thirst_state']?.toString()),
          );

    return TreeSnapshot(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      shape: json['shape']?.toString(),
      shapePart: (json['shape_part'] as num?)?.toInt(),
      shapeParts: (json['shape_parts'] as num?)?.toInt(),
      enduresDays: (json['endures_days'] as num?)?.toInt(),
      daysOnTree: (json['days_on_tree'] as num?)?.toInt() ?? 0,
      nextStageFrom: (json['next_stage_from'] as num?)?.toInt(),
      thirst: thirst,
      thirsty: json['thirsty'] == true,
      dead: json['dead'] == true,
      plantedOn: json['planted_on']?.toString(),
    );
  }
}
