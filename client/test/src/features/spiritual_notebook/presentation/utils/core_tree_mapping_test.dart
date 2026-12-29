import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_tree_mapping.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';

void main() {
  const mapping = CoreTreeMapping();

  TreeSnapshot treeOf({
    int stage = 1,
    String? shape,
    int? shapePart,
    TreeThirstState state = TreeThirstState.watered,
    int level = 0,
    bool thirsty = false,
    bool dead = false,
  }) => TreeSnapshot(
    stage: stage,
    shape: shape,
    shapePart: shapePart,
    daysOnTree: 0,
    thirst: TreeThirst(level: level, state: state),
    thirsty: thirsty,
    dead: dead,
  );

  group('the stage drawn', () {
    for (final (shape, drawn) in const [
      ('seed', TreeStage.seed),
      ('sprout', TreeStage.sprout),
      ('seedling', TreeStage.sapling),
      ('young_tree', TreeStage.young),
      ('leafy_tree', TreeStage.leafy),
      ('big_tree', TreeStage.big),
      ('fruiting_tree', TreeStage.big),
      ('perennial_tree', TreeStage.big),
    ]) {
      test('for the Core shape $shape is $drawn', () {
        expect(mapping.inputOf(treeOf(shape: shape)).stage, drawn);
      });
    }

    test("comes from the program's stage when the Core sends no shape", () {
      const program = CoreTreeMapping(
        stages: [
          ProgramTreeStageDef(
            stage: 9,
            name: 'young_tree',
            part: 1,
            parts: 3,
            fromCompleteDays: 25,
            enduresDays: 5,
          ),
        ],
      );

      expect(program.inputOf(treeOf(stage: 9)).stage, TreeStage.young);
    });

    test('a shape the Core sends wins over the program stage', () {
      const program = CoreTreeMapping(
        stages: [
          ProgramTreeStageDef(
            stage: 3,
            name: 'sprout',
            part: 1,
            parts: 3,
            fromCompleteDays: 3,
            enduresDays: 7,
          ),
        ],
      );

      expect(
        program.inputOf(treeOf(stage: 3, shape: 'leafy_tree')).stage,
        TreeStage.leafy,
      );
    });

    for (final (stage, drawn) in const [
      (2, TreeStage.seed),
      (5, TreeStage.sprout),
      (8, TreeStage.sapling),
      (11, TreeStage.young),
      (15, TreeStage.leafy),
      (20, TreeStage.big),
      (30, TreeStage.big),
    ]) {
      test('without a shape or a program, stage $stage is $drawn', () {
        expect(mapping.inputOf(treeOf(stage: stage)).stage, drawn);
      });
    }

    test('an unknown shape is drawn from the stage', () {
      expect(
        mapping.inputOf(treeOf(stage: 9, shape: 'tree')).stage,
        TreeStage.young,
      );
    });
  });

  group('the ground', () {
    test('is empty before the first stage when nothing names a shape', () {
      expect(mapping.inputOf(treeOf(stage: 0)).emptyGround, isTrue);
    });

    test('holds a tree once the Core names its shape', () {
      expect(
        mapping.inputOf(treeOf(stage: 0, shape: 'seed')).emptyGround,
        isFalse,
      );
    });
  });

  group('the fruit', () {
    test('of a fruiting tree is its shape part', () {
      expect(
        mapping.inputOf(treeOf(shape: 'fruiting_tree', shapePart: 3)).fruits,
        3,
      );
    });

    test('of a perennial tree without a part is one', () {
      expect(mapping.inputOf(treeOf(shape: 'perennial_tree')).fruits, 1);
    });

    test('of a tree that does not bear fruit is none', () {
      expect(
        mapping.inputOf(treeOf(shape: 'big_tree', shapePart: 4)).fruits,
        0,
      );
    });
  });

  group('the thirst drawn', () {
    for (final (state, drawn) in const [
      (TreeThirstState.watered, Thirst.watered),
      (TreeThirstState.thirsty, Thirst.thirsty),
      (TreeThirstState.wilting, Thirst.wilting),
      (TreeThirstState.lastDay, Thirst.lastDay),
      (TreeThirstState.dead, Thirst.dead),
    ]) {
      test('for the Core state ${state.wireName} is $drawn', () {
        expect(mapping.inputOf(treeOf(state: state)).thirst, drawn);
      });
    }

    test('without a state is thirsty when the Core says the tree is', () {
      expect(
        mapping
            .inputOf(treeOf(state: TreeThirstState.none, thirsty: true))
            .thirst,
        Thirst.thirsty,
      );
    });

    test('without a state is watered otherwise', () {
      expect(
        mapping.inputOf(treeOf(state: TreeThirstState.none)).thirst,
        Thirst.watered,
      );
    });

    test('of a dead tree is dead whatever its thirst state says', () {
      expect(mapping.inputOf(treeOf(dead: true)).thirst, Thirst.dead);
    });
  });

  group('the thirst intensity', () {
    test('is none without a thirst level', () {
      expect(
        mapping.inputOf(treeOf(state: TreeThirstState.thirsty)).thirstIntensity,
        0,
      );
    });

    test('of the first hours of thirst is half a step', () {
      expect(
        mapping
            .inputOf(treeOf(state: TreeThirstState.thirsty, level: 1))
            .thirstIntensity,
        0.5 / 14,
      );
    });

    test('of a watered tree at level 1 is none', () {
      expect(mapping.inputOf(treeOf(level: 1)).thirstIntensity, 0);
    });

    test('grows one step per level', () {
      expect(
        mapping
            .inputOf(treeOf(state: TreeThirstState.wilting, level: 8))
            .thirstIntensity,
        7 / 14,
      );
    });

    test('is full at the last level and beyond', () {
      expect(
        mapping
            .inputOf(treeOf(state: TreeThirstState.lastDay, level: 20))
            .thirstIntensity,
        1,
      );
    });
  });
}
