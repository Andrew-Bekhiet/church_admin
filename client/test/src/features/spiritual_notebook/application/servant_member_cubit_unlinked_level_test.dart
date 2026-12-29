import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_update_result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/member_cubit_harness.dart';

void main() {
  const choice = MemberCubitHarness.choice;
  const saved = MemberCubitHarness.saved;
  const forbidden = MemberCubitHarness.forbidden;

  late MemberCubitHarness harness;
  late Completer<LevelUpdateResult> answer;
  late List<String> opIds;

  setUp(() {
    harness = MemberCubitHarness();
    answer = harness.answer;
    opIds = harness.opIds;
  });

  ServantMemberCubit build() => harness.build();

  group('ServantMemberCubit level of one not activated', () {
    const unlinked = ServantMemberUnlinked(canSetLevel: true);

    blocTest<ServantMemberCubit, ServantMemberState>(
      'one not activated has the level saved on his page',
      setUp: () => harness.answerLevel(() async => saved),
      build: build,
      seed: () => unlinked,
      act: (cubit) => cubit.setLevel('person-1', choice),
      expect: () => [
        ServantMemberUnlinked.from(
          unlinked,
          writeOnItsWay: ServantMemberWrite.level,
        ),
        ServantMemberUnlinked.from(
          unlinked,
          levelAndPart: choice,
          outcome: const LevelSaved('2026-12-22'),
        ),
      ],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a level the Core forbids one not activated is not offered again',
      setUp: () => harness.answerLevel(() async => throw forbidden),
      build: build,
      seed: () => unlinked,
      act: (cubit) => cubit.setLevel('person-1', choice),
      verify: (cubit) => expect(
        cubit.state,
        const ServantMemberUnlinked(outcome: LevelSaveFailed(forbidden)),
      ),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a second level for one not activated sends nothing',
      setUp: () => harness.answerLevel(() => answer.future),
      build: build,
      seed: () => unlinked,
      act: (cubit) async {
        unawaited(cubit.setLevel('person-1', choice));
        await cubit.setLevel('person-1', choice);
      },
      verify: (_) => expect(opIds, hasLength(1)),
    );
  });
}
