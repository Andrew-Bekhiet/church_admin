import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_streak_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgramCatalog', () {
    test('reads every field of the program the Core answers', () {
      final program = ProgramCatalog.fromJson(const {
        'id': 'program-1',
        'stage': 'prep',
        'skin': 'skin_prep',
        'version': 5,
        'version_id': 'version-5',
        'items': [
          {
            'key': 'bible',
            'type': 'count',
            'target': 2,
            'core': true,
            'reminder_time': '20:00',
            'calendar': 'coptic',
          },
        ],
        'levels': {
          'count': 4,
          'parts_per_level': 2,
          'days_per_part': 60,
          'names': ['البذرة'],
        },
        'tree': {
          'stages': [
            {
              'stage': 2,
              'name': 'sprout',
              'part': 1,
              'parts': 3,
              'from_complete_days': 10,
              'endures_days': 14,
            },
          ],
        },
        'streak': {
          'counted_items': ['bible'],
          'milestones': {
            'first': [7],
            'every': 30,
          },
        },
      });

      expect(
        program,
        const ProgramCatalog(
          id: 'program-1',
          stage: 'prep',
          skin: 'skin_prep',
          version: 5,
          versionId: 'version-5',
          items: [
            ProgramItemDef(
              key: 'bible',
              type: CoreItemType.count,
              target: 2,
              core: true,
              reminderTime: '20:00',
              calendar: 'coptic',
            ),
          ],
          levels: ProgramLevelsDef(
            count: 4,
            partsPerLevel: 2,
            daysPerPart: 60,
            names: ['البذرة'],
          ),
          treeStages: [
            ProgramTreeStageDef(
              stage: 2,
              name: 'sprout',
              part: 1,
              parts: 3,
              fromCompleteDays: 10,
              enduresDays: 14,
            ),
          ],
          streak: ProgramStreakDef(
            countedItems: ['bible'],
            firstMilestones: [7],
            milestoneEvery: 30,
          ),
        ),
      );
    });

    test("a program the Core answers with no fields is the servants' first "
        'version, with eight levels and nothing in it', () {
      expect(
        ProgramCatalog.fromJson(const {}),
        const ProgramCatalog(
          id: '',
          stage: 'servant',
          skin: 'skin_servant',
          version: 1,
          versionId: '',
          items: [],
          levels: ProgramLevelsDef(
            count: 8,
            partsPerLevel: 3,
            daysPerPart: 120,
            names: [],
          ),
          treeStages: [],
          streak: ProgramStreakDef(
            countedItems: [],
            firstMilestones: [],
            milestoneEvery: 0,
          ),
        ),
      );
    });

    test('items and tree stages that are not objects are skipped', () {
      final program = ProgramCatalog.fromJson(const {
        'items': [
          {'key': 'bible'},
          'prayer',
        ],
        'tree': {
          'stages': [
            7,
            {'name': 'sprout'},
          ],
        },
      });

      expect(program.items.map((item) => item.key), ['bible']);
      expect(program.treeStages.map((stage) => stage.name), ['sprout']);
    });

    test('levels, a tree and a streak that are not objects read as if the '
        'Core had sent none', () {
      final program = ProgramCatalog.fromJson(const {
        'levels': 8,
        'tree': ['seed'],
        'streak': 'none',
      });

      expect(program, ProgramCatalog.fromJson(const {}));
    });
  });

  group('ProgramItemDef', () {
    test('an item with no fields is a check of one that is not core', () {
      expect(
        ProgramItemDef.fromJson(const {}),
        const ProgramItemDef(
          key: '',
          type: CoreItemType.check,
          target: 1,
          core: false,
        ),
      );
    });
  });

  group('ProgramTreeStageDef', () {
    test('a tree stage with no fields is the seed, from the first day, for '
        'a week', () {
      expect(
        ProgramTreeStageDef.fromJson(const {}),
        const ProgramTreeStageDef(
          stage: 1,
          name: 'seed',
          part: 1,
          parts: 1,
          fromCompleteDays: 1,
          enduresDays: 7,
        ),
      );
    });
  });
}
