import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

class MockUuid extends Mock implements Uuid {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  group('ServantMemberRuleCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockCoreGroupRulesApi groupRulesApi;

    const classCohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      parentRef: 'svc:service-1',
      deleted: false,
    );
    const ruleSetter = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {
          CoreServantPermission.view,
          CoreServantPermission.setRule,
        },
      },
    );
    const prayer = RuleItem(
      key: 'prayer_prime',
      type: CoreItemType.check,
      target: 1,
      core: true,
    );
    const programRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      weekdays: [
        RuleWeekday(weekday: 0, items: [prayer]),
      ],
      offeredItems: [prayer],
    );
    const loaded = ServantMemberRuleLoaded(
      today: CairoDay(year: 2026, month: 12, day: 22),
      rule: programRule,
      canSetRule: true,
    );

    setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      groupRulesApi = MockCoreGroupRulesApi();
      when(
        () => supervisionApi.getPersonRule('person-1'),
      ).thenAnswer((_) async => programRule);
    });

    group('«ضيف بند» on his own rule', () {
      final customKey = RegExp(r'^c_[0-9a-f]{8}$');
      const praying = NewCustomItem(
        title: 'صلاة للفصل',
        type: CoreItemType.count,
        target: 3,
      );
      const acts = BibleBook(
        code: 'ACT',
        name: 'أعمال الرسل',
        chapters: 28,
        testament: BibleTestament.newTestament,
      );
      const effectiveDate = CairoDay(year: 2026, month: 12, day: 8);
      final today = Clock.fixed(DateTime.utc(2026, 12, 1, 10));
      List<RuleWeekday>? sentWeekdays;

      ServantMemberRuleCubit buildCubit({Uuid uuid = const Uuid()}) =>
          ServantMemberRuleCubit(
            supervisionApi: supervisionApi,
            groupRulesApi: groupRulesApi,
            featureFlags: followUpOn,
            personRef: 'person-1',
            role: ruleSetter,
            cohort: classCohort,
            uuid: uuid,
          );

      void answerSave() {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenAnswer((invocation) async {
          sentWeekdays =
              invocation.namedArguments[#weekdays] as List<RuleWeekday>;

          return programRule;
        });
      }

      setUp(() => sentWeekdays = null);

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'a free item is put on every day with a key of its own',
        build: buildCubit,
        seed: () => loaded,
        act: (cubit) => cubit.addItem(praying),
        verify: (cubit) {
          final added = (cubit.state as ServantMemberRuleLoaded).draft.items
              .singleWhere(
                (grouped) => grouped.onFirstDay.title == praying.title,
              );

          expect(added.key, matches(customKey));
          expect(added.days, {
            CoreWeekday.sunday,
            CoreWeekday.monday,
            CoreWeekday.tuesday,
            CoreWeekday.wednesday,
            CoreWeekday.thursday,
            CoreWeekday.friday,
            CoreWeekday.saturday,
          });
        },
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'two free items that draw the same key both stay, each with its own',
        build: () {
          final uuid = MockUuid();
          final drawn = [
            'aaaaaaaa-0000-4000-8000-000000000000',
            'aaaaaaaa-0000-4000-8000-000000000000',
            'bbbbbbbb-0000-4000-8000-000000000000',
          ].iterator;
          when(uuid.v4).thenAnswer((_) {
            drawn.moveNext();

            return drawn.current;
          });

          return buildCubit(uuid: uuid);
        },
        seed: () => loaded,
        act: (cubit) => cubit
          ..addItem(praying)
          ..addItem(praying),
        verify: (cubit) => expect(
          [
            for (final grouped
                in (cubit.state as ServantMemberRuleLoaded).draft.items)
              if (grouped.onFirstDay.title == praying.title) grouped.key,
          ],
          ['c_aaaaaaaa', 'c_bbbbbbbb'],
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'the books a reading picks from are read',
        build: () {
          when(groupRulesApi.getBibleBooks).thenAnswer((_) async => [acts]);

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) => cubit.loadBooks(),
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).bibleBooks.books,
          [acts],
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'a new reading is sent counting its chapters from the day the rule '
        'starts',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) => withClock(today, () {
          cubit
            ..addItem(
              const NewReadingItem(
                book: acts,
                fromChapter: 1,
                toChapter: 28,
                chaptersPerDay: 1,
              ),
            )
            ..chooseStart(effectiveDate);

          return cubit.saveRule();
        }),
        verify: (_) => expect(
          sentWeekdays?.first.items.last.reading?.startDate,
          effectiveDate.wire,
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'a free item goes to the Core with its title',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) {
          cubit.addItem(praying);

          return cubit.saveRule();
        },
        verify: (_) => expect(
          sentWeekdays?.first.toWriteJson()['items'],
          [
            {'key': 'prayer_prime', 'target': 1},
            {
              'key': matches(customKey),
              'target': praying.target,
              'custom': {
                'title': praying.title,
                'type': praying.type.wireName,
              },
            },
          ],
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'what was added is no unsaved change once the rule is saved',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) {
          cubit.addItem(praying);

          return cubit.saveRule();
        },
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).hasUnsavedChanges,
          isFalse,
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        "a new item takes no key of the coming rule's",
        build: () {
          final uuid = MockUuid();
          final drawn = [
            'aaaaaaaa-0000-4000-8000-000000000000',
            'bbbbbbbb-0000-4000-8000-000000000000',
          ];
          when(uuid.v4).thenAnswer((_) => drawn.removeAt(0));

          return buildCubit(uuid: uuid);
        },
        seed: () => ServantMemberRuleLoaded(
          today: const CairoDay(year: 2026, month: 12, day: 22),
          canSetRule: true,
          rule: RuleView(
            source: RuleSource.personal,
            setByKind: 'account',
            weekdays: const [],
            offeredItems: const [prayer],
            upcoming: RuleView(
              source: RuleSource.personal,
              setByKind: 'account',
              effectiveDate: '2027-01-10',
              weekdays: [
                RuleWeekday(
                  weekday: 0,
                  items: [prayer.copyWith(key: 'c_aaaaaaaa')],
                ),
              ],
              offeredItems: const [],
            ),
          ),
        ),
        act: (cubit) => cubit.addItem(praying),
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).draft.items.single.key,
          'c_bbbbbbbb',
        ),
      );
    });
  });
}
