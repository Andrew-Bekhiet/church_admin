import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/member_cubit_harness.dart';

void main() {
  const loaded = MemberCubitHarness.loaded;
  const choice = MemberCubitHarness.choice;
  const saved = MemberCubitHarness.saved;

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

  group('ServantMemberCubit, one write at a time', () {
    const sent = EncouragementResult(sent: ['person-1'], skippedReasons: {});
    const limited = CoreRateLimitedException(
      message: 'limit',
      retryAfterSeconds: 60,
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level is not saved while an encouragement is on its way',
      setUp: () {
        harness
          ..answerEncouragement(() async {
            await answer.future;

            return sent;
          })
          ..answerLevel(() async => saved);
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(harness.encourage(cubit));
        await cubit.setLevel('person-1', choice);
      },
      verify: (cubit) => expect(opIds, isEmpty),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'no encouragement is sent while a level is on its way',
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
        await cubit.sendEncouragement(
          cohortId: 'cohort-1',
          personRef: 'person-1',
        );
      },
      verify: (cubit) => expect(cubit.state, isA<ServantMemberLevelSaving>()),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'an encouragement answered after a refresh leaves what the refresh read',
      setUp: () {
        harness.answerPage();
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
        expect(harness.shownOn(cubit.state).streak, 8);
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'an encouragement shown as sent stays so through a level save',
      setUp: () {
        harness
          ..answerEncouragement(() async => sent)
          ..answerLevel(() async => saved);
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await harness.encourage(cubit);
        await cubit.setLevel('person-1', choice);
      },
      verify: (cubit) {
        expect(cubit.state, isA<ServantMemberLevelSaved>());
        expect(harness.marksOn(cubit.state).encouragementSent, isTrue);
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a page refreshed during an encouragement still shows it on its way, and '
      'takes no level',
      setUp: () {
        harness
          ..answerEncouragement(() async {
            await answer.future;

            return sent;
          })
          ..answerLevel(() async => saved)
          ..answerPage();
      },
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        unawaited(harness.encourage(cubit));
        await cubit.loadPerson('person-1');
        await cubit.setLevel('person-1', choice);
      },
      verify: (cubit) {
        expect(cubit.state, isA<ServantMemberEncouraging>());
        expect(opIds, isEmpty);
      },
    );

    for (final (outcome, fails, result) in [
      ('sent', false, isA<ServantMemberEncouraged>()),
      ('refused', true, isA<ServantMemberEncourageFailed>()),
    ]) {
      blocTest<ServantMemberCubit, ServantMemberState>(
        'an encouragement $outcome while the page is loading is said on the '
        'page that loads',
        setUp: () => harness.answerEncouragement(() async {
          await answer.future;

          return fails ? throw limited : sent;
        }),
        build: build,
        seed: () => loaded,
        act: (cubit) async {
          final read = Completer<void>();
          harness.answerPage(after: read.future);
          final send = harness.encourage(cubit);
          final refresh = cubit.loadPerson('person-1');
          answer.complete(saved);
          await send;
          read.complete();
          await refresh;
        },
        verify: (cubit) {
          expect(cubit.state, result);
          expect(harness.marksOn(cubit.state).encouragementSent, !fails);
        },
      );
    }
  });
}
