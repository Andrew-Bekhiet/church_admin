import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const serviceCohort = CoreCohort(
    id: 'cohort-2',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
  );
  const fromClass = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 1,
    core: true,
    source: ItemSource(kind: RuleSource.cohort, cohortId: 'cohort-1'),
  );
  const fromService = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 1,
    core: false,
    source: ItemSource(kind: RuleSource.cohort, cohortId: 'cohort-2'),
  );

  group('RuleView.groupItemsTitle', () {
    for (final (name, items, title) in [
      ('a class rule alone', [fromClass], 'من قانون الفصل'),
      ('a service rule alone', [fromService], 'من قانون الخدمة'),
      (
        'a class rule and a service rule',
        [fromClass, fromService],
        'من قوانين جماعية',
      ),
    ]) {
      test('items of $name are headed «$title»', () {
        final rule = RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          offeredItems: const [],
          weekdays: [RuleWeekday(weekday: 0, items: items)],
        );

        expect(
          rule.groupItemsTitleIn(t, known: const [classCohort, serviceCohort]),
          title,
        );
      });
    }

    test('an item a class gives one day and a service another is headed by '
        'neither alone', () {
      final rule = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        offeredItems: const [],
        weekdays: [
          const RuleWeekday(weekday: 0, items: [fromClass]),
          RuleWeekday(
            weekday: 1,
            items: [fromClass.copyWith(source: fromService.source)],
          ),
        ],
      );

      expect(
        rule.groupItemsTitleIn(t, known: const [classCohort, serviceCohort]),
        'من قوانين جماعية',
      );
    });
  });
}
