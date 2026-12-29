import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/move_plan.dart';

void main() {
  const oldFile = 'lib/src/features/old/area.dart';
  const newFile = 'lib/src/features/places/area.dart';

  test('a moved library takes its generated files and its test along', () {
    final plan = MovePlan.parse(
      ['$oldFile -> $newFile'],
      trackedFiles: {
        oldFile,
        'lib/src/features/old/area.g.dart',
        'test/src/features/old/area_test.dart',
      },
    );

    expect(plan.moves, {
      oldFile: newFile,
      'lib/src/features/old/area.g.dart': 'lib/src/features/places/area.g.dart',
      'test/src/features/old/area_test.dart':
          'test/src/features/places/area_test.dart',
    });
  });

  test('a plan that has run already has nothing to move or report', () {
    final plan = MovePlan.parse(
      ['empties lib/src/features/old', '$oldFile -> $newFile'],
      trackedFiles: {newFile},
    );

    expect(plan.moves, isEmpty);
    expect(plan.problemsBeside([]), isEmpty);
  });

  test('a file that is at neither end of its line is reported as gone', () {
    final plan = MovePlan.parse(['$oldFile -> $newFile'], trackedFiles: {});

    expect(plan.problemsBeside([]), [contains('gone: $oldFile')]);
  });

  test('a file no plan names is reported as new in the emptied folder', () {
    const unplannedFile = 'lib/src/features/old/street.dart';
    const plannedBeside = 'lib/src/features/old/person.dart';
    final trackedFiles = {oldFile, unplannedFile, plannedBeside};
    final plan = MovePlan.parse(
      ['empties lib/src/features/old', '$oldFile -> $newFile'],
      trackedFiles: trackedFiles,
    );
    final planBeside = MovePlan.parse(
      ['$plannedBeside -> lib/src/features/people/person.dart'],
      trackedFiles: trackedFiles,
    );

    expect(plan.problemsBeside([planBeside]), [
      contains('new: $unplannedFile'),
    ]);
  });

  test('a move onto a file that exists is reported', () {
    final plan = MovePlan.parse(
      ['$oldFile -> $newFile'],
      trackedFiles: {oldFile, newFile},
    );

    expect(plan.problemsBeside([]), [contains('taken: $newFile')]);
  });
}
