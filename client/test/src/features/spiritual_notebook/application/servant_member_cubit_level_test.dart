import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_update_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/member_cubit_harness.dart';

void main() {
  const loaded = MemberCubitHarness.loaded;
  const newRule = MemberCubitHarness.newRule;
  const choice = MemberCubitHarness.choice;
  const saved = MemberCubitHarness.saved;
  const forbidden = MemberCubitHarness.forbidden;
  const offline = MemberCubitHarness.offline;

  final saving = ServantMemberLoaded.from(
    loaded,
    writeOnItsWay: ServantMemberWrite.level,
  );

  late MemberCubitHarness harness;
  late MockCoreSupervisionApi supervisionApi;
  late Completer<LevelUpdateResult> answer;
  late List<String> opIds;

  setUp(() {
    harness = MemberCubitHarness();
    supervisionApi = harness.supervisionApi;
    answer = harness.answer;
    opIds = harness.opIds;
  });

  ServantMemberCubit build() => harness.build();

  group('ServantMemberCubit level', () {
    blocTest<ServantMemberCubit, ServantMemberState>(
      'the page shows the level the Core saved, and the day it counts from',
      setUp: () => harness.answerLevel(() async => saved),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.setLevel('person-1', choice),
      verify: (cubit) {
        expect(cubit.state.outcome, const LevelSaved('2026-12-22'));
        expect(harness.shownOn(cubit.state), (level: 3, part: 2, streak: 5));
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
      setUp: () => harness.answerLevel(() async => throw forbidden),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.setLevel('person-1', choice),
      expect: () => [
        saving,
        ServantMemberLoaded.from(
          loaded,
          canSetLevel: false,
          outcome: const LevelSaveFailed(forbidden),
        ),
      ],
    );

    for (final (outcome, fails) in [('saved', false), ('refused', true)]) {
      blocTest<ServantMemberCubit, ServantMemberState>(
        'a rule read again while a level is being $outcome stays on the page',
        setUp: () {
          harness
            ..answerLevel(() async {
              final result = await answer.future;

              return fails ? throw forbidden : result;
            })
            ..answerPage();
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
        harness
          ..answerLevel(() => answer.future)
          ..answerPage();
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
          expect(harness.shownOn(cubit.state), (level: 3, part: 2, streak: 8)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a page refreshed during a level save still shows the save on its way, '
      'and takes no second one',
      setUp: () {
        harness
          ..answerLevel(() => answer.future)
          ..answerPage();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.loadPerson('person-1');
        unawaited(cubit.setLevel('person-1', choice));
      },
      verify: (cubit) {
        expect(cubit.state.writeOnItsWay, ServantMemberWrite.level);
        expect(opIds, hasLength(1));
      },
    );

    for (final (outcome, fails) in [('saved', false), ('refused', true)]) {
      blocTest<ServantMemberCubit, ServantMemberState>(
        'a level $outcome while the page is loading again is shown on the page '
        'that loads',
        setUp: () => harness.answerLevel(() async {
          final result = await answer.future;

          return fails ? throw forbidden : result;
        }),
        build: build,
        seed: () => loaded,
        act: (cubit) async {
          final read = Completer<void>();
          harness.answerPage(after: read.future);
          final save = cubit.setLevel('person-1', choice);
          final refresh = cubit.loadPerson('person-1');
          answer.complete(saved);
          await save;
          if (!fails) harness.answerPage(level: choice);
          read.complete();
          await refresh;
        },
        verify: (cubit) {
          expect(harness.shownOn(cubit.state), (
            level: fails ? 2 : 3,
            part: fails ? 1 : 2,
            streak: 8,
          ));
        },
      );
    }

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a second level while one is on its way sends nothing',
      setUp: () => harness.answerLevel(() => answer.future),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.setLevel('person-1', const LevelAndPart(level: 4, part: 1));
      },
      verify: (cubit) => expect(opIds, hasLength(1)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level answered after the page is gone changes nothing',
      setUp: () => harness.answerLevel(() => answer.future),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final save = cubit.setLevel('person-1', choice);
        await cubit.close();
        answer.complete(saved);
        await save;
      },
      expect: () => [saving],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'another level after a lost answer is a new write every time',
      setUp: () => harness.answerLevel(() async => throw offline),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.setLevel('person-1', const LevelAndPart(level: 2, part: 2));
        await cubit.setLevel('person-1', const LevelAndPart(level: 3, part: 2));
        await cubit.setLevel('person-1', const LevelAndPart(level: 2, part: 2));
      },
      verify: (cubit) => expect(opIds.toSet(), hasLength(3)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'the same level again after a lost answer is the same write',
      setUp: () => harness.answerLevel(() async => throw offline),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.setLevel('person-1', choice);
        await cubit.setLevel('person-1', choice);
      },
      verify: (cubit) => expect(opIds, [opIds.first, opIds.first]),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'with follow-up off a level says «قريبا» and sends nothing',
      setUp: () {
        harness
          ..answerLevel(() async => saved)
          ..flags = FakeFeatureFlagsRepo();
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
      'a level refused after a refresh replaced the page is still said',
      setUp: () {
        harness.answerLevel(() async {
          await answer.future;

          throw forbidden;
        });
        when(
          () => supervisionApi.getPersonSummary('person-1'),
        ).thenThrow(forbidden);
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final save = cubit.setLevel('person-1', choice);
        await cubit.loadPerson('person-1');
        answer.complete(saved);
        await save;
      },
      verify: (cubit) {
        expect(cubit.state, isA<ServantMemberLoadFailed>());
        expect(cubit.state.outcome, const LevelSaveFailed(forbidden));
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level already said is not put over what a later refresh reads',
      setUp: () {
        harness
          ..answerLevel(() async => saved)
          ..answerPage();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.setLevel('person-1', choice);
        await cubit.loadPerson('person-1');
      },
      verify: (cubit) {
        expect(cubit.state.runtimeType, ServantMemberLoaded);
        expect(harness.shownOn(cubit.state), (level: 2, part: 1, streak: 8));
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level the Core forbids is not offered again, even after a refresh',
      setUp: () {
        harness
          ..answerLevel(() async => throw forbidden)
          ..answerPage();
      },
      build: build,
      seed: () => ServantMemberLoaded.from(loaded, canSetLevel: true),
      act: (cubit) async {
        await cubit.setLevel('person-1', choice);
        await cubit.loadPerson('person-1');
      },
      verify: (cubit) =>
          expect(harness.marksOn(cubit.state).canSetLevel, isFalse),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level saved during a refresh stays when an encouragement follows it',
      setUp: () {
        harness
          ..answerLevel(() async => saved)
          ..answerEncouragement(
            () async => const EncouragementResult(
              sent: ['person-1'],
              skippedReasons: {},
            ),
          );
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final read = Completer<void>();
        harness.answerPage(after: read.future);
        final refresh = cubit.loadPerson('person-1');
        await cubit.setLevel('person-1', choice);
        await harness.encourage(cubit);
        harness.answerPage(level: choice);
        read.complete();
        await refresh;
      },
      verify: (cubit) {
        expect(harness.shownOn(cubit.state), (level: 3, part: 2, streak: 8));
        expect(harness.marksOn(cubit.state).encouragementSent, isTrue);
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a refresh that cannot read his rule keeps the one shown',
      setUp: () {
        harness.answerPage();
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenThrow(offline);
      },
      build: build,
      seed: () => ServantMemberLoaded.from(loaded, rule: newRule),
      act: (cubit) => cubit.loadPerson('person-1'),
      verify: (cubit) =>
          expect((cubit.state as ServantMemberLoaded).rule, newRule),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a person the Core no longer has replaces the page',
      setUp: () => when(
        () => supervisionApi.getPersonSummary('person-1'),
      ).thenThrow(const CoreNotFoundException(message: 'gone')),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.loadPerson('person-1'),
      expect: () => [isA<ServantMemberLoadFailed>()],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a refresh keeps the page on screen while it reads',
      setUp: () => harness.answerPage(),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.loadPerson('person-1'),
      expect: () => [isA<ServantMemberLoaded>()],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a refresh that fails for the net keeps the page and says why each time',
      setUp: () => when(
        () => supervisionApi.getPersonSummary('person-1'),
      ).thenThrow(offline),
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.loadPerson('person-1');
        await cubit.loadPerson('person-1');
      },
      expect: () => [
        ServantMemberLoaded.from(
          loaded,
          outcome: const RefreshFailed(offline),
        ),
        loaded,
        ServantMemberLoaded.from(
          loaded,
          outcome: const RefreshFailed(offline),
        ),
      ],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a refresh that fails during a level save leaves the save on its way',
      setUp: () {
        harness.answerLevel(() => answer.future);
        when(
          () => supervisionApi.getPersonSummary('person-1'),
        ).thenThrow(offline);
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.loadPerson('person-1');
      },
      expect: () => [saving],
    );
  });
}
