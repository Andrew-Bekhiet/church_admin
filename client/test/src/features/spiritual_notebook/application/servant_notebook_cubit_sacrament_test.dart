import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_result.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const serverError = ServantNotebookCubitFixture.serverError;
  final fixedNow = ServantNotebookCubitFixture.fixedNow;
  const yesterday = '2026-11-30';

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  group('ServantNotebookCubit sacraments', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'communion is recorded on the day shown, not on today',
      setUp: () {
        when(() => fixture.notebookApi.getDay(profile.id, yesterday))
            .thenAnswer(
              (_) async => DayView(
                day: yesterday,
                editable: true,
                complete: false,
                items: const [],
                progress: ServantNotebookCubitFixture.progress,
              ),
            );
        when(
          () => fixture.notebookApi.recordSacrament(
            profileId: profile.id,
            opId: any(named: 'opId'),
            kind: SacramentKind.communion.wire,
            date: any(named: 'date'),
          ),
        ).thenAnswer(
          (_) async => const SacramentResult(
            kind: 'communion',
            date: yesterday,
            source: 'self',
          ),
        );
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        await withClock(Clock.fixed(fixedNow), () async {
          await cubit.sendQueuedMarksThenLoadDay(yesterday);
          await cubit.recordSacrament(SacramentKind.communion);
        });
      },
      verify: (_) => verify(
        () => fixture.notebookApi.recordSacrament(
          profileId: profile.id,
          opId: any(named: 'opId'),
          kind: SacramentKind.communion.wire,
          date: yesterday,
        ),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a sacrament is recorded once, however often it is tapped',
      setUp: () {
        final recorded = Completer<SacramentResult>();
        when(
          () => fixture.notebookApi.recordSacrament(
            profileId: profile.id,
            opId: any(named: 'opId'),
            kind: SacramentKind.communion.wire,
            date: day,
          ),
        ).thenAnswer((_) => recorded.future);
        Timer.run(
          () => recorded.complete(
            const SacramentResult(kind: 'communion', date: day, source: 'self'),
          ),
        );
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        await withClock(Clock.fixed(fixedNow), () async {
          final first = cubit.recordSacrament(SacramentKind.communion);
          await cubit.recordSacrament(SacramentKind.communion);
          await first;
        });
      },
      verify: (cubit) {
        expect(
          cubit.state,
          isA<ServantNotebookNotified>().having(
            (s) => s.notice,
            'notice',
            isA<SacramentRecorded>(),
          ),
        );
        verify(
          () => fixture.notebookApi.recordSacrament(
            profileId: profile.id,
            opId: any(named: 'opId'),
            kind: SacramentKind.communion.wire,
            date: day,
          ),
        ).called(1);
      },
    );

    for (final (name, lostAnswer) in const <(String, CoreApiException)>[
      ('no network', CoreNetworkException(message: 'Offline')),
      ('a server error', serverError),
    ]) {
      blocTest<ServantNotebookCubit, ServantNotebookState>(
        'a sacrament retried after $name reuses its op_id',
        setUp: () {
          int calls = 0;
          when(
            () => fixture.notebookApi.recordSacrament(
              profileId: profile.id,
              opId: any(named: 'opId'),
              kind: SacramentKind.confession.wire,
              date: day,
            ),
          ).thenAnswer((_) async {
            calls++;
            if (calls == 1) throw lostAnswer;

            return const SacramentResult(
              kind: 'confession',
              date: day,
              source: 'self',
            );
          });
        },
        build: () => fixture.buildCubit(),
        act: (cubit) async {
          await pumpEventQueue();
          await withClock(Clock.fixed(fixedNow), () async {
            await cubit.recordSacrament(SacramentKind.confession);
            await cubit.recordSacrament(SacramentKind.confession);
          });
        },
        verify: (_) {
          final opIds = verify(
            () => fixture.notebookApi.recordSacrament(
              profileId: profile.id,
              opId: captureAny(named: 'opId'),
              kind: SacramentKind.confession.wire,
              date: day,
            ),
          ).captured;
          expect(opIds, hasLength(2));
          expect(opIds.toSet(), hasLength(1));
        },
      );
    }
  });
}
