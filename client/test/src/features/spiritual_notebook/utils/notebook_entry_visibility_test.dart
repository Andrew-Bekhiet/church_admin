import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CoreCohort cohort(
    String id, {
    CoreCohortKind kind = CoreCohortKind.classCohort,
    bool deleted = false,
  }) => CoreCohort(
    id: id,
    ref: 'grp:$id',
    name: id,
    kind: kind,
    deleted: deleted,
  );

  group('myClass', () {
    final servants = cohort('servants', kind: CoreCohortKind.servants);
    final firstClass = cohort('first');
    final secondClass = cohort('second');

    test('is the selected class', () {
      final bootstrap = SpiritualNotebookBootstrapLoaded(
        cohorts: [firstClass, secondClass],
        selectedCohort: secondClass,
      );

      expect(bootstrap.myClass, secondClass);
    });

    test('is the first class when the servants are selected', () {
      final bootstrap = SpiritualNotebookBootstrapLoaded(
        cohorts: [servants, firstClass],
        selectedCohort: servants,
      );

      expect(bootstrap.myClass, firstClass);
    });

    test('skips a deleted class', () {
      final bootstrap = SpiritualNotebookBootstrapLoaded(
        cohorts: [cohort('gone', deleted: true), secondClass],
      );

      expect(bootstrap.myClass, secondClass);
    });

    test('is none for a servant who only follows servants', () {
      final bootstrap = SpiritualNotebookBootstrapLoaded(
        cohorts: [servants],
        selectedCohort: servants,
      );

      expect(bootstrap.myClass, isNull);
    });

    test('is none before the cohorts load', () {
      expect(const SpiritualNotebookBootstrapLoading().myClass, isNull);
    });
  });
}
