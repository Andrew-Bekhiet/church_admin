import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:collection/collection.dart';

extension TreeSnapshotNamedByStages on TreeSnapshot {
  /// This tree with the shape the program's [stages] give its stage, when the
  /// Core sends it without one (`/v1/people/:ref/summary` does): the class
  /// list names the same tree by the shape its summary sends.
  TreeSnapshot namedBy(List<ProgramTreeStageDef> stages) {
    if (shape != null) return this;
    final named = stages.firstWhereOrNull((def) => def.stage == stage);
    if (named == null) return this;

    return TreeSnapshot(
      stage: stage,
      daysOnTree: daysOnTree,
      thirst: thirst,
      thirsty: thirsty,
      dead: dead,
      shape: named.name,
      shapePart: shapePart ?? named.part,
      shapeParts: shapeParts ?? named.parts,
      enduresDays: enduresDays,
      nextStageFrom: nextStageFrom,
      plantedOn: plantedOn,
    );
  }
}
