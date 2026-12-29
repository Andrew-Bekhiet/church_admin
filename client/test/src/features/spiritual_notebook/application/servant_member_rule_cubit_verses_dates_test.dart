import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_outside_dates.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: [],
    weekdays: [],
  );
  const verses = NewVersesItem(
    DatedVerses(
      days: [
        DatedPassage(
          date: '2026-12-28',
          book: 'MAT',
          bookName: 'إنجيل متى',
          chapter: 5,
          fromVerse: 1,
          toVerse: 4,
        ),
      ],
    ),
    chosenDays: {CoreWeekday.monday},
  );
  const laterStart = CairoDay(year: 2027, month: 1, day: 3);
  final noon = Clock.fixed(DateTime.utc(2026, 12, 27, 10));

  late MockCoreSupervisionApi supervisionApi;

  setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    when(
      () => supervisionApi.getPersonRule('person-1'),
    ).thenAnswer((_) async => rule);
    when(
      () => supervisionApi.setPersonRule(
        personRef: any(named: 'personRef'),
        opId: any(named: 'opId'),
        effectiveDate: any(named: 'effectiveDate'),
        weekdays: any(named: 'weekdays'),
      ),
    ).thenThrow(const CoreNetworkException(message: 'offline'));
  });

  ServantMemberRuleCubit build() => ServantMemberRuleCubit(
    personRef: 'person-1',
    cohort: const CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    ),
    supervisionApi: supervisionApi,
    groupRulesApi: MockCoreGroupRulesApi(),
    role: const CoreUserRole(
      isPriest: true,
      churchWide: {CoreServantPermission.setRule},
      byCohortRef: {},
    ),
    featureFlags: FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    ),
  );

  Future<void> addVerses(ServantMemberRuleCubit cubit) async {
    await cubit.loadRule();
    cubit.addItem(verses);
  }

  void verifyNothingSent() => verifyNever(
    () => supervisionApi.setPersonRule(
      personRef: any(named: 'personRef'),
      opId: any(named: 'opId'),
      effectiveDate: any(named: 'effectiveDate'),
      weekdays: any(named: 'weekdays'),
    ),
  );

  group("A member's rule with verses chosen by day", () {
    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'is not sent once its first day moves past a new date, tapped twice',
      build: build,
      act: (cubit) => withClock(noon, () async {
        await addVerses(cubit);
        cubit.chooseStart(laterStart);
        await cubit.saveRule();
        await cubit.saveRule();
      }),
      verify: (cubit) {
        expect(
          cubit.state,
          isA<ServantMemberRuleSaveBlocked>().having(
            (state) => state.versesOutsideDates,
            'the date left out',
            isA<VersesOutsideDates>()
                .having(
                  (outside) => outside.item.ownNameInRule,
                  'the verses',
                  'إنجيل متى ٥',
                )
                .having(
                  (outside) => outside.date,
                  'their date',
                  const CairoDay(year: 2026, month: 12, day: 28),
                )
                .having((outside) => outside.isAfterEnd, 'after end', isFalse),
          ),
        );
        verifyNothingSent();
      },
    );

    const held = RuleItem(
      key: 'v_0a0b0c0d',
      type: CoreItemType.check,
      target: 1,
      core: false,
      verses: DatedVerses(
        days: [
          DatedPassage(
            date: '2026-12-20',
            book: 'MAT',
            chapter: 5,
            fromVerse: 1,
            toVerse: 4,
          ),
        ],
      ),
    );
    const holdingPast = RuleView(
      source: RuleSource.personal,
      setByKind: 'account',
      offeredItems: [],
      weekdays: [
        RuleWeekday(weekday: 0, items: [held]),
      ],
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'is sent after another item changes, a past date it holds and all',
      build: () {
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenAnswer((_) async => holdingPast);

        return build();
      },
      act: (cubit) => withClock(noon, () async {
        await cubit.loadRule();
        cubit.addItem(
          const NewCustomItem(
            title: 'زيارة مريض',
            type: CoreItemType.check,
            target: 1,
          ),
        );
        await cubit.saveRule();
      }),
      verify: (cubit) =>
          expect(cubit.state, isA<ServantMemberRuleSaveFailed>()),
    );

    const split = RuleItem(
      key: 'v_1a1b1c1d',
      type: CoreItemType.check,
      target: 1,
      core: false,
      verses: SplitVerses(
        book: 'MAT',
        chapter: 5,
        perDay: 4,
        startDate: '2026-12-13',
        lastDay: '2027-01-06',
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'says no last day of a split once its first day moves',
      build: () {
        when(() => supervisionApi.getPersonRule('person-1')).thenAnswer(
          (_) async => const RuleView(
            source: RuleSource.personal,
            setByKind: 'account',
            offeredItems: [],
            weekdays: [
              RuleWeekday(weekday: 0, items: [split]),
            ],
          ),
        );

        return build();
      },
      act: (cubit) => withClock(noon, () async {
        await cubit.loadRule();
        cubit.chooseStart(laterStart);
      }),
      verify: (cubit) {
        final loaded = cubit.state as ServantMemberRuleLoaded;

        expect(
          loaded.entries.single.item.verses,
          isA<SplitVerses>().having((split) => split.lastDay, 'last day', null),
        );
      },
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'is sent when its first day is on the new date',
      build: build,
      act: (cubit) => withClock(noon, () async {
        await addVerses(cubit);
        cubit.chooseStart(const CairoDay(year: 2026, month: 12, day: 28));
        await cubit.saveRule();
      }),
      verify: (cubit) =>
          expect(cubit.state, isA<ServantMemberRuleSaveFailed>()),
    );
  });
}
