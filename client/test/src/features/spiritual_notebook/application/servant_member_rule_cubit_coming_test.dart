import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_item_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/fake_core_server.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const priest = CoreUserRole(
    isPriest: true,
    churchWide: {CoreServantPermission.view, CoreServantPermission.setRule},
    byCohortRef: {},
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
  );
  const today = CairoDay(year: 2026, month: 12, day: 22);
  const comingDate = CairoDay(year: 2027, month: 1, day: 3);
  final noon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));

  List<RuleWeekday> weekOf(List<RuleItem> Function(int day) itemsOf) => [
    for (int day = 0; day < DateTime.daysPerWeek; day++)
      RuleWeekday(weekday: day, items: itemsOf(day)),
  ];

  RuleView ruleWith(RuleView coming) => RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: const [prime, bible],
    weekdays: weekOf((day) => [prime, if (day == 5) bible]),
    upcoming: coming,
  );

  final ownComing = ruleWith(
    RuleView(
      source: RuleSource.personal,
      setByKind: 'account',
      effectiveDate: comingDate.wire,
      offeredItems: const [],
      weekdays: weekOf((_) => [prime, bible]),
    ),
  );

  ServantMemberRuleCubit build() => ServantMemberRuleCubit(
    personRef: 'person-1',
    cohort: classCohort,
    supervisionApi: CoreSupervisionApi(http: FakeCoreServer().httpClient),
    groupRulesApi: CoreGroupRulesApi(http: FakeCoreServer().httpClient),
    role: priest,
    featureFlags: FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    ),
  );

  ServantMemberRuleLoaded loaded(RuleView rule) =>
      ServantMemberRuleLoaded(today: today, rule: rule, canSetRule: true);

  ServantMemberRuleLoaded loadedOf(ServantMemberRuleCubit cubit) =>
      cubit.state as ServantMemberRuleLoaded;

  Set<CoreWeekday>? daysOf(ServantMemberRuleCubit cubit, RuleItem item) =>
      loadedOf(cubit).draft.itemWith(item.key)?.days;

  group('ServantMemberRuleCubit and the coming rule', () {
    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a new number alone leaves the coming rule's days",
      build: build,
      seed: () => loaded(ownComing),
      act: (cubit) async {
        final form = RuleItemFormController(entry: loadedOf(cubit).entries[1])
          ..target.setValue('5');
        final edit = await form.validatedEdit();
        form.dispose();
        if (edit == null) return;
        cubit.editItem(edit);
        withClock(noon, () => cubit.chooseStart(comingDate));
      },
      verify: (cubit) =>
          expect(daysOf(cubit, bible), WeekdaySet.everyDay.days.toSet()),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "no first day after the coming rule's first day is taken",
      build: build,
      seed: () => loaded(ownComing),
      act: (cubit) =>
          withClock(noon, () => cubit.chooseStart(comingDate.plusDays(7))),
      verify: (cubit) => expect(loadedOf(cubit).firstDay, today),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a coming class's full rule that lists no items starts from those "
      'offered today',
      build: build,
      seed: () => loaded(
        ruleWith(
          RuleView(
            source: RuleSource.cohort,
            setByKind: 'account',
            effectiveDate: comingDate.wire,
            offeredItems: const [],
            weekdays: const [],
            fullRuleSource: const ItemSource(kind: RuleSource.cohort),
          ),
        ),
      ),
      act: (cubit) => withClock(noon, () => cubit.chooseStart(comingDate)),
      verify: (cubit) => expect(
        loadedOf(cubit).draft.items.map((item) => item.key),
        [prime.key, bible.key],
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'an item taken out and added again returns to the days it had',
      build: build,
      seed: () => loaded(ownComing),
      act: (cubit) => cubit
        ..editItem(const RemoveRuleItem(bible))
        ..addItem(const NewProgramItem(bible)),
      verify: (cubit) => expect(daysOf(cubit, bible), {CoreWeekday.friday}),
    );
  });
}
