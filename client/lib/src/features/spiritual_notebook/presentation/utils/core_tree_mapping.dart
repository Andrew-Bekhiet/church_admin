import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:collection/collection.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';

/// The Core's tree as Khen Etfi's [LivingTree] draws it: the rules of the
/// youth app's `treeInputOf`, on Church Admin's own types.
///
/// The Core decides the tree; this only picks the drawing for it.
class CoreTreeMapping {
  // The Core counts thirst in levels 1 to 15 (the program's
  // `tree.thirst_levels`): 14 steps from the first to the last.
  static const double _thirstSteps = 14;
  static const int _lastSeedStage = 2;
  static const int _lastSproutStage = 5;
  static const int _lastSeedlingStage = 8;
  static const int _lastYoungTreeStage = 11;
  static const int _lastLeafyTreeStage = 15;
  static const int _lastBigTreeStage = 20;
  static const int _lastFruitingTreeStage = 25;

  // Level 1 is also the first hours of thirst (core-api `thirstOf`): half a
  // step draws that tree drier than a watered one and wetter than level 2.
  static const double _firstHoursOfThirst = 0.5;

  /// The program's stages: they name the shape of a tree the Core sends
  /// without one.
  final List<ProgramTreeStageDef> stages;

  const CoreTreeMapping({this.stages = const []});

  TreeInput inputOf(TreeSnapshot tree) {
    final stageDef = stages.firstWhereOrNull((def) => def.stage == tree.stage);
    final namedShape =
        TreeShape.maybeFromWire(tree.shape) ??
        TreeShape.maybeFromWire(stageDef?.name);
    final emptyGround = namedShape == null && tree.stage <= 0;
    final shape = namedShape ?? _shapeAtStage(tree.stage);
    final thirst = _thirstOf(tree);

    return TreeInput(
      stage: _stageDrawnFor(shape),
      thirst: thirst,
      fruits: shape.bearsFruit ? tree.shapePart ?? 1 : 0,
      thirstIntensity: _thirstIntensityOf(thirst, tree.thirst.level),
      emptyGround: emptyGround,
    );
  }

  TreeStage _stageDrawnFor(TreeShape shape) => switch (shape) {
    TreeShape.seed => TreeStage.seed,
    TreeShape.sprout => TreeStage.sprout,
    TreeShape.seedling => TreeStage.sapling,
    TreeShape.youngTree => TreeStage.young,
    TreeShape.leafyTree => TreeStage.leafy,
    TreeShape.bigTree ||
    TreeShape.fruitingTree ||
    TreeShape.perennialTree => TreeStage.big,
  };

  // The shape of each of the program's thirty stages (core-api
  // `program_v5_tree_rules`), for a tree that comes with neither a shape
  // nor its program.
  TreeShape _shapeAtStage(int stage) => switch (stage) {
    <= _lastSeedStage => TreeShape.seed,
    <= _lastSproutStage => TreeShape.sprout,
    <= _lastSeedlingStage => TreeShape.seedling,
    <= _lastYoungTreeStage => TreeShape.youngTree,
    <= _lastLeafyTreeStage => TreeShape.leafyTree,
    <= _lastBigTreeStage => TreeShape.bigTree,
    <= _lastFruitingTreeStage => TreeShape.fruitingTree,
    _ => TreeShape.perennialTree,
  };

  Thirst _thirstOf(TreeSnapshot tree) {
    if (tree.dead) return Thirst.dead;

    return switch (tree.thirst.state) {
      TreeThirstState.watered => Thirst.watered,
      TreeThirstState.thirsty => Thirst.thirsty,
      TreeThirstState.wilting => Thirst.wilting,
      TreeThirstState.lastDay => Thirst.lastDay,
      TreeThirstState.dead => Thirst.dead,
      TreeThirstState.none => tree.thirsty ? Thirst.thirsty : Thirst.watered,
    };
  }

  double _thirstIntensityOf(Thirst thirst, int level) {
    if (level <= 0) return 0;

    final steps = switch (thirst) {
      Thirst.thirsty ||
      Thirst.wilting ||
      Thirst.lastDay when level == 1 => _firstHoursOfThirst,
      _ => level - 1.0,
    };

    return (steps / _thirstSteps).clamp(0.0, 1.0);
  }
}
