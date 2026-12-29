import 'package:church_admin/church_admin.dart';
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
    final namedShape = [
      tree.shape,
      stages.firstWhereOrNull((def) => def.stage == tree.stage)?.name,
    ].firstWhereOrNull((shape) => _stageDrawnFor(shape) != null);
    final emptyGround = namedShape == null && tree.stage <= 0;
    final shape = namedShape ?? _shapeAtStage(tree.stage);
    final thirst = _thirstOf(tree);

    return TreeInput(
      stage: _stageDrawnFor(shape) ?? TreeStage.seed,
      thirst: thirst,
      fruits: shape == 'fruiting_tree' || shape == 'perennial_tree'
          ? tree.shapePart ?? 1
          : 0,
      thirstIntensity: _thirstIntensityOf(thirst, tree.thirst.level),
      emptyGround: emptyGround,
    );
  }

  TreeStage? _stageDrawnFor(String? shape) => switch (shape) {
    'seed' => TreeStage.seed,
    'sprout' => TreeStage.sprout,
    'seedling' => TreeStage.sapling,
    'young_tree' => TreeStage.young,
    'leafy_tree' => TreeStage.leafy,
    'big_tree' || 'fruiting_tree' || 'perennial_tree' => TreeStage.big,
    _ => null,
  };

  // The shape of each of the program's thirty stages (core-api
  // `program_v5_tree_rules`), for a tree that comes with neither a shape
  // nor its program.
  String _shapeAtStage(int stage) => switch (stage) {
    <= _lastSeedStage => 'seed',
    <= _lastSproutStage => 'sprout',
    <= _lastSeedlingStage => 'seedling',
    <= _lastYoungTreeStage => 'young_tree',
    <= _lastLeafyTreeStage => 'leafy_tree',
    <= _lastBigTreeStage => 'big_tree',
    <= _lastFruitingTreeStage => 'fruiting_tree',
    _ => 'perennial_tree',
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
