import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockUuid extends Mock implements Uuid {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  group('ServantMemberRuleCubit', () {
    late MockCoreSupervisionApi supervisionApi;

    const classCohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      parentRef: 'svc:service-1',
      deleted: false,
    );
    const servantsCohort = CoreCohort(
      id: 'servants-1',
      ref: 'svc:service-1:servants',
      name: 'خدام ابتدائي',
      kind: CoreCohortKind.servants,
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
    const viewer = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {CoreServantPermission.view},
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
      rule: programRule,
      level: 1,
      part: 2,
      canSetRule: true,
    );
    const offline = CoreNetworkException(message: 'offline');

    setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      when(
        () => supervisionApi.getPersonRule('person-1'),
      ).thenAnswer((_) async => programRule);
    });

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a servant with set_rule on the class may change the rule and the level',
      build: () => ServantMemberRuleCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
        personRef: 'person-1',
        role: ruleSetter,
        cohort: classCohort,
        level: 1,
        part: 2,
      ),
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) => expect(cubit.state, loaded),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a servant without set_rule only reads the rule',
      build: () => ServantMemberRuleCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
        personRef: 'person-1',
        role: viewer,
        cohort: classCohort,
      ),
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) => expect(
        cubit.state,
        const ServantMemberRuleLoaded(rule: programRule, canSetRule: false),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'on a servants cohort set_rule on the service is not enough: only the '
      "priest sets a servant's rule",
      build: () => ServantMemberRuleCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
        personRef: 'person-1',
        role: ruleSetter,
        cohort: servantsCohort,
      ),
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) => expect(
        cubit.state,
        const ServantMemberRuleLoaded(rule: programRule, canSetRule: false),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a rule that cannot be read says why',
      build: () {
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenThrow(offline);

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) =>
          expect(cubit.state, const ServantMemberRuleLoadFailed(offline)),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a saved rule replaces the shown one, sent from the chosen Cairo day',
      build: () {
        const personalRule = RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          setByName: 'أستاذ مينا',
          effectiveDate: '2026-12-08',
          weekdays: [],
          offeredItems: [prayer],
        );
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: '2026-12-08',
            weekdays: any(named: 'weekdays'),
          ),
        ).thenAnswer((_) async => personalRule);

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.saveRule(
        effectiveDate: const CairoDay(year: 2026, month: 12, day: 8),
        weekdays: const [],
      ),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberRuleSaved>().having(
          (saved) => saved.rule.source,
          'source',
          RuleSource.personal,
        ),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a 403 on saving takes the editing away',
      build: () {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenThrow(const CoreForbiddenException(message: ''));

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.saveRule(
        effectiveDate: const CairoDay(year: 2026, month: 12, day: 8),
        weekdays: const [],
      ),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberRuleSaveFailed>().having(
          (failed) => failed.canSetRule,
          'canSetRule',
          isFalse,
        ),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a new level shows with the day it starts on',
      build: () {
        when(
          () => supervisionApi.setPersonLevel(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            level: 2,
            part: 1,
          ),
        ).thenAnswer(
          (_) async => const LevelUpdateResult(
            level: 2,
            part: 1,
            levelSince: '2026-12-08',
            completeDays: 0,
            daysNeeded: 120,
          ),
        );

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.setLevel(level: 2, part: 1),
      verify: (cubit) => expect(
        cubit.state,
        ServantMemberLevelSaved.from(
          const ServantMemberRuleLoaded(
            rule: programRule,
            level: 2,
            part: 1,
            canSetRule: true,
          ),
          '2026-12-08',
        ),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a level change while a rule is being saved sends nothing',
      build: () {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenAnswer((_) => Completer<RuleView>().future);

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      seed: () => loaded,
      act: (cubit) {
        unawaited(
          cubit.saveRule(
            effectiveDate: const CairoDay(year: 2026, month: 12, day: 8),
            weekdays: const [],
          ),
        );
        unawaited(cubit.setLevel(level: 2, part: 1));
      },
      verify: (_) => verifyNever(
        () => supervisionApi.setPersonLevel(
          personRef: any(named: 'personRef'),
          opId: any(named: 'opId'),
          level: any(named: 'level'),
          part: any(named: 'part'),
        ),
      ),
    );
    group('«+ بند» on his own rule', () {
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
      List<RuleWeekday>? sentWeekdays;

      ServantMemberRuleCubit buildCubit({Uuid uuid = const Uuid()}) =>
          ServantMemberRuleCubit(
            supervisionApi: supervisionApi,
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
        'a free item is listed with a key of its own',
        build: buildCubit,
        seed: () => loaded,
        act: (cubit) => cubit.addItem(praying),
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).addedItems.single,
          isA<RuleItem>()
              .having((item) => item.key, 'key', matches(customKey))
              .having((item) => item.title, 'title', praying.title),
        ),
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
          when(uuid.v4).thenAnswer((_) => (drawn..moveNext()).current);

          return buildCubit(uuid: uuid);
        },
        seed: () => loaded,
        act: (cubit) => cubit
          ..addItem(praying)
          ..addItem(praying),
        verify: (cubit) => expect(
          {
            for (final item
                in (cubit.state as ServantMemberRuleLoaded).addedItems)
              item.key,
          },
          hasLength(2),
        ),
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'the books a reading picks from are read',
        build: () {
          when(supervisionApi.getBibleBooks).thenAnswer((_) async => [acts]);

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) => cubit.loadBooks(),
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).books,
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
        act: (cubit) {
          const reading = NewReadingItem(
            book: acts,
            fromChapter: 1,
            toChapter: 28,
            chaptersPerDay: 1,
          );
          final item = reading.toRuleItem(newKeyHex: () => '0000abcd');

          return cubit.saveRule(
            effectiveDate: effectiveDate,
            weekdays: [
              RuleWeekday(weekday: 0, items: [item]),
            ],
          );
        },
        verify: (_) => expect(
          sentWeekdays?.single.items.single.reading?.startDate,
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
        act: (cubit) => cubit.saveRule(
          effectiveDate: effectiveDate,
          weekdays: [
            RuleWeekday(
              weekday: 0,
              items: [praying.toRuleItem(newKeyHex: () => '0000abcd')],
            ),
          ],
        ),
        verify: (_) => expect(
          sentWeekdays?.single.toWriteJson()['items'],
          [
            {
              'key': 'c_0000abcd',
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
        'what «+ بند» added is cleared once the rule is saved',
        build: () {
          answerSave();

          return buildCubit();
        },
        seed: () => loaded,
        act: (cubit) async {
          cubit.addItem(praying);
          await cubit.saveRule(effectiveDate: effectiveDate, weekdays: []);
        },
        verify: (cubit) => expect(
          (cubit.state as ServantMemberRuleLoaded).addedItems,
          isEmpty,
        ),
      );
    });
  });
}
