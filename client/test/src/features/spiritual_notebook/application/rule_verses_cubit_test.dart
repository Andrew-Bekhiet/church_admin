import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/own_rule_server.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  // Tuesday noon in Cairo.
  final clock = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
  const split = SplitVerses(
    book: 'MAT',
    chapter: 5,
    perDay: 4,
    message: 'اقرا بهدوء',
  );
  const newSplit = NewVersesItem(
    split,
    chosenDays: {CoreWeekday.sunday, CoreWeekday.wednesday},
  );
  late MockCoreGroupRulesApi groupRulesApi;

  String? startDateIn(Iterable<RuleWeekday> weekdays) => weekdays
      .expand((day) => day.items)
      .map((item) => item.verses)
      .whereType<SplitVerses>()
      .first
      .startDate;

  setUpAll(() {
    registerFallbackValue(<RuleWeekday>[]);
    registerFallbackValue(GroupRuleMode.add);
  });

  setUp(() => groupRulesApi = MockCoreGroupRulesApi());

  group("A class's rule", () {
    const service = CoreCohort(
      id: 'service-1',
      ref: 'svc:service-1',
      name: 'ابتدائي',
      kind: CoreCohortKind.service,
      deleted: false,
      canSetRule: true,
    );
    late List<RuleWeekday> sent;

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      "a new split starts on the rule's first day",
      build: () {
        when(
          () => groupRulesApi.createCohortRule(
            cohortId: any(named: 'cohortId'),
            opId: any(named: 'opId'),
            audiences: any(named: 'audiences'),
            mode: any(named: 'mode'),
            startsOn: any(named: 'startsOn'),
            weekdays: any(named: 'weekdays'),
            endsOn: any(named: 'endsOn'),
          ),
        ).thenAnswer((invocation) async {
          sent = invocation.namedArguments[#weekdays] as List<RuleWeekday>;

          return const GroupRule(
            id: 'rule-1',
            cohortId: 'service-1',
            cohortName: 'ابتدائي',
            audiences: [GroupAudience.members],
            mode: GroupRuleMode.add,
            startsOn: '2026-12-22',
            canEdit: true,
            reaches: 3,
            current: GroupRuleVersion(
              effectiveDate: '2026-12-22',
              weekdays: [],
            ),
          );
        });

        return withClock(
          clock,
          () => GroupRuleEditorCubit(
            cohort: service,
            offered: const [],
            groupRulesApi: groupRulesApi,
          ),
        );
      },
      act: (cubit) => withClock(clock, () async {
        cubit.addItem(newSplit);
        await cubit.save();
      }),
      verify: (_) => expect(startDateIn(sent), '2026-12-22'),
    );
  });

  group("A member's rule", () {
    late MockCoreSupervisionApi supervisionApi;
    late List<RuleWeekday> sent;
    const rule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      weekdays: [],
      offeredItems: [],
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a new split starts on the rule's chosen first day",
      build: () {
        supervisionApi = MockCoreSupervisionApi();
        when(
          () => supervisionApi.setPersonRule(
            personRef: any(named: 'personRef'),
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenAnswer((invocation) async {
          sent = invocation.namedArguments[#weekdays] as List<RuleWeekday>;

          return rule;
        });

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          groupRulesApi: groupRulesApi,
          featureFlags: FakeFeatureFlagsRepo(
            enableSpiritualNotebookSupervision: true,
          ),
          personRef: 'person-1',
          role: const CoreUserRole(
            isPriest: true,
            churchWide: {},
            byCohortRef: {},
          ),
          cohort: const CoreCohort(
            id: 'cohort-1',
            ref: 'cls:class-1',
            name: 'فصل تالتة',
            kind: CoreCohortKind.classCohort,
            deleted: false,
          ),
        );
      },
      seed: () => const ServantMemberRuleLoaded(
        today: CairoDay(year: 2026, month: 12, day: 22),
        rule: rule,
        canSetRule: true,
      ),
      act: (cubit) => withClock(clock, () async {
        cubit
          ..addItem(newSplit)
          ..chooseStart(const CairoDay(year: 2026, month: 12, day: 29));
        await cubit.saveRule();
      }),
      verify: (_) => expect(startDateIn(sent), '2026-12-29'),
    );
  });

  group('His own items', () {
    late OwnRuleServer server;

    setUp(() {
      server = OwnRuleServer()
        ..reply(OwnRuleReplies.ownRulePath, [
          OwnRuleReplies.ownRule((_) => []),
        ])
        ..reply(OwnRuleReplies.rulePath, [OwnRuleReplies.rule()]);
    });

    OwnRuleCubit newCubit() => OwnRuleCubit(
      profileId: OwnRuleReplies.profileId,
      notebookApi: CoreNotebookApi(http: server.httpClient),
    );

    SplitVerses versesOf(OwnRuleState state) =>
        (state as OwnRuleEditing).draft.items.single.onFirstDay.verses!
            as SplitVerses;

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a new split carries no message and starts today',
      build: newCubit,
      act: (cubit) => withClock(clock, () async {
        await cubit.load();
        cubit.addItem(newSplit);
        await cubit.save();
      }),
      verify: (_) {
        final put = server
            .requestsTo(OwnRuleReplies.ownRulePath)
            .lastWhere((request) => request.method == 'PUT');
        final sundays =
            ((put.data as Json)['weekdays'] as List<Object?>).first! as Json;

        expect(
          ((sundays['items'] as List<Object?>).single! as Json)['verses'],
          {
            'mode': 'split',
            'book': 'MAT',
            'chapter': 5,
            'per_day': 4,
            'start_date': '2026-12-22',
            'remind_at': null,
          },
        );
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an edit of his verses carries no message either',
      build: newCubit,
      act: (cubit) => withClock(clock, () async {
        await cubit.load();
        cubit.addItem(newSplit);
        cubit.editItem(
          SetRuleVerses(
            (cubit.state as OwnRuleEditing).draft.items.single.onFirstDay,
            split.copyWith(perDay: 2),
            days: const {CoreWeekday.monday},
          ),
        );
      }),
      verify: (cubit) => expect(
        (versesOf(cubit.state).perDay, versesOf(cubit.state).message),
        (2, null),
      ),
    );
  });
}
