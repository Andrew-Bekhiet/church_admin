import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  const summary = PersonSummary(
    personRef: 'person-1',
    linked: true,
    needsEncouragement: false,
    level: 2,
    part: 1,
    streak: 5,
  );
  const loaded = ServantMemberLoaded(
    summary: summary,
    lastSevenDays: [],
    medals: MedalCollection(earned: [], locked: []),
  );
  const newRule = RuleView(
    source: RuleSource.personal,
    setByKind: 'servant',
    weekdays: [],
    offeredItems: [],
  );
  const choice = LevelChoice(level: 3, part: 2);
  const saved = LevelUpdateResult(
    level: 3,
    part: 2,
    levelSince: '2026-12-22',
    completeDays: 0,
    daysNeeded: 120,
  );
  const forbidden = CoreForbiddenException(message: 'No set_rule');
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreSupervisionApi supervisionApi;
  late FakeFeatureFlagsRepo flags;
  late Completer<LevelUpdateResult> answer;
  late List<String> opIds;

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    flags = FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
      enableSpiritualNotebookGroupRules: true,
    );
    answer = Completer<LevelUpdateResult>();
    opIds = [];
  });

  ServantMemberCubit build() =>
      ServantMemberCubit(supervisionApi: supervisionApi, featureFlags: flags);

  void answerLevel(Future<LevelUpdateResult> Function() reply) =>
      when(
        () => supervisionApi.setPersonLevel(
          personRef: 'person-1',
          opId: any(named: 'opId'),
          level: any(named: 'level'),
          part: any(named: 'part'),
        ),
      ).thenAnswer((invocation) {
        opIds.add(invocation.namedArguments[#opId] as String);

        return reply();
      });

  /// The page reads as [loaded] does, with [streak] days in a row.
  void answerPage({int streak = 8, Future<void>? after}) {
    when(() => supervisionApi.getPersonSummary('person-1')).thenAnswer((
      _,
    ) async {
      await after;

      return summary.copyWith(streak: streak);
    });
    when(
      () => supervisionApi.getPersonDayRange(
        'person-1',
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => supervisionApi.getPersonMedals('person-1'),
    ).thenAnswer((_) async => loaded.medals);
    when(
      () => supervisionApi.getPersonRule('person-1'),
    ).thenAnswer((_) async => newRule);
  }

  ({int? level, int? part, int? streak}) shownOn(ServantMemberState state) {
    final page = state as ServantMemberLoaded;

    return (
      level: page.summary.level,
      part: page.summary.part,
      streak: page.summary.streak,
    );
  }

  group('ServantMemberCubit level', () {
    blocTest<ServantMemberCubit, ServantMemberState>(
      'the page shows the level the Core saved, and the day it counts from',
      setUp: () => answerLevel(() async => saved),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.setLevel('person-1', choice),
      verify: (cubit) {
        expect(
          cubit.state,
          isA<ServantMemberLevelSaved>().having(
            (state) => state.levelSince,
            'levelSince',
            '2026-12-22',
          ),
        );
        expect(shownOn(cubit.state), (level: 3, part: 2, streak: 5));
        verify(
          () => supervisionApi.setPersonLevel(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            level: 3,
            part: 2,
          ),
        );
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level the Core refuses leaves the page as it was, and says why',
      setUp: () => answerLevel(() async => throw forbidden),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.setLevel('person-1', choice),
      expect: () => [
        ServantMemberLevelSaving.from(loaded),
        ServantMemberLevelSaveFailed.from(loaded, forbidden),
      ],
    );

    for (final (outcome, fails) in [('saved', false), ('refused', true)]) {
      blocTest<ServantMemberCubit, ServantMemberState>(
        'a rule read again while a level is being $outcome stays on the page',
        setUp: () {
          answerLevel(() async {
            final result = await answer.future;

            return fails ? throw forbidden : result;
          });
          answerPage();
        },
        build: build,
        seed: () => loaded,
        act: (cubit) async {
          final save = cubit.setLevel('person-1', choice);
          await cubit.reloadRule('person-1');
          answer.complete(saved);
          await save;
        },
        verify: (cubit) => expect(
          (cubit.state as ServantMemberLoaded).rule,
          newRule,
        ),
      );
    }

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a page refreshed during a level save keeps what it read and takes the '
      'level when it is answered',
      setUp: () {
        answerLevel(() => answer.future);
        answerPage();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final save = cubit.setLevel('person-1', choice);
        await cubit.loadPerson('person-1');
        answer.complete(saved);
        await save;
      },
      verify: (cubit) =>
          expect(shownOn(cubit.state), (level: 3, part: 2, streak: 8)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a page refreshed during a level save still shows the save on its way, '
      'and takes no second one',
      setUp: () {
        answerLevel(() => answer.future);
        answerPage();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.loadPerson('person-1');
        unawaited(cubit.setLevel('person-1', choice));
      },
      verify: (cubit) {
        expect(cubit.state, isA<ServantMemberLevelSaving>());
        expect(opIds, hasLength(1));
      },
    );

    for (final (outcome, fails, result) in [
      ('saved', false, isA<ServantMemberLevelSaved>()),
      ('refused', true, isA<ServantMemberLevelSaveFailed>()),
    ]) {
      blocTest<ServantMemberCubit, ServantMemberState>(
        'a level $outcome while the page is loading again is said on the page '
        'that loads',
        setUp: () => answerLevel(() async {
          final result = await answer.future;

          return fails ? throw forbidden : result;
        }),
        build: build,
        seed: () => loaded,
        act: (cubit) async {
          final read = Completer<void>();
          answerPage(after: read.future);
          final save = cubit.setLevel('person-1', choice);
          final refresh = cubit.loadPerson('person-1');
          answer.complete(saved);
          await save;
          read.complete();
          await refresh;
        },
        verify: (cubit) {
          expect(cubit.state, result);
          expect(shownOn(cubit.state), (
            level: fails ? 2 : 3,
            part: fails ? 1 : 2,
            streak: 8,
          ));
        },
      );
    }

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a second level while one is on its way sends nothing',
      setUp: () => answerLevel(() => answer.future),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.setLevel('person-1', const LevelChoice(level: 4, part: 1));
      },
      verify: (cubit) => expect(opIds, hasLength(1)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level answered after the page is gone changes nothing',
      setUp: () => answerLevel(() => answer.future),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final save = cubit.setLevel('person-1', choice);
        await cubit.close();
        answer.complete(saved);
        await save;
      },
      expect: () => [ServantMemberLevelSaving.from(loaded)],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'another level after a lost answer is a new write every time',
      setUp: () => answerLevel(() async => throw offline),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.setLevel('person-1', const LevelChoice(level: 2, part: 2));
        await cubit.setLevel('person-1', const LevelChoice(level: 3, part: 2));
        await cubit.setLevel('person-1', const LevelChoice(level: 2, part: 2));
      },
      verify: (cubit) => expect(opIds.toSet(), hasLength(3)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'the same level again after a lost answer is the same write',
      setUp: () => answerLevel(() async => throw offline),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.setLevel('person-1', choice);
        await cubit.setLevel('person-1', choice);
      },
      verify: (cubit) => expect(opIds, [opIds.first, opIds.first]),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level is not saved while an encouragement is on its way',
      setUp: () => answerLevel(() async => saved),
      build: build,
      seed: () => ServantMemberEncouraging.from(loaded),
      act: (cubit) => cubit.setLevel('person-1', choice),
      verify: (cubit) => expect(opIds, isEmpty),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'no encouragement is sent while a level is on its way',
      setUp: () {
        answerLevel(() => answer.future);
        answerPage();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.loadPerson('person-1');
        await cubit.sendEncouragement(
          cohortId: 'cohort-1',
          personRef: 'person-1',
        );
      },
      verify: (cubit) => expect(cubit.state, isA<ServantMemberLevelSaving>()),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'with follow-up off a level says «قريبا» and sends nothing',
      setUp: () {
        answerLevel(() async => saved);
        flags = FakeFeatureFlagsRepo();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.setLevel('person-1', choice),
      verify: (cubit) {
        expect(cubit.state, const ServantMemberComingSoon());
        expect(opIds, isEmpty);
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'an encouragement answered after a refresh leaves what the refresh read',
      setUp: () {
        answerPage();
        when(
          () => supervisionApi.encourage(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
            personRefs: ['person-1'],
          ),
        ).thenAnswer((_) async {
          await answer.future;

          return const EncouragementResult(
            sent: ['person-1'],
            skippedReasons: {},
          );
        });
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final send = cubit.sendEncouragement(
          cohortId: 'cohort-1',
          personRef: 'person-1',
        );
        await cubit.loadPerson('person-1');
        answer.complete(saved);
        await send;
      },
      verify: (cubit) {
        expect(cubit.state, isA<ServantMemberEncouraged>());
        expect(shownOn(cubit.state).streak, 8);
      },
    );
  });
}
