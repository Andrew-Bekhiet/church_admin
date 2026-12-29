import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

/// An item of his own or the default rule whose target a class's or
/// service's `add` rule raised: what it says, and what his own rule keeps.
void main() {
  const classCohort = CoreCohort(
    id: 'class-1',
    ref: 'cls:1',
    name: 'رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const serviceCohort = CoreCohort(
    id: 'service-1',
    ref: 'svc:1',
    name: 'ثانوي',
    kind: CoreCohortKind.service,
    deleted: false,
  );
  const known = [classCohort, serviceCohort];

  RuleItem raisedBy(CoreCohort cohort) => RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 9,
    core: true,
    source: const ItemSource(kind: RuleSource.personal),
    ownTarget: 3,
    raisedBy: ItemSource(
      kind: RuleSource.cohort,
      cohortId: cohort.id,
      cohortName: cohort.name,
      ruleId: 'rule-${cohort.id}',
    ),
  );

  group('A raised item', () {
    test("says which class's rule raised it and to what", () {
      expect(
        raisedBy(classCohort).raisedIn(t, known: known),
        'زوّده قانون فصل رابعة لـ ٩',
      );
    });

    test("says which service's rule raised it, never «قانون الفصل»", () {
      expect(
        raisedBy(serviceCohort).raisedIn(t, known: known),
        'زوّده قانون خدمة ثانوي لـ ٩',
      );
    });

    test('an item no rule raised says nothing of it', () {
      const plain = RuleItem(
        key: 'bible',
        type: CoreItemType.count,
        target: 3,
        core: true,
      );

      expect(plain.raisedIn(t, known: known), isNull);
    });

    test('his own part holds it at his own target', () {
      final raised = raisedBy(classCohort);
      final rule = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        fullRuleSource: const ItemSource(kind: RuleSource.personal),
        offeredItems: const [],
        weekdays: [
          RuleWeekday(weekday: 0, items: [raised]),
        ],
      );

      expect(
        [
          for (final day in rule.ownPart.weekdays)
            for (final item in day.items) item.target,
        ],
        [raised.ownTarget],
      );
    });
  });
}
