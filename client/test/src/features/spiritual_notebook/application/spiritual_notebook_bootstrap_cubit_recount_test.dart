import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  const firstClass = ServantRequestsFixtures.firstClass;

  late MockCoreSupervisionApi supervisionApi;
  late SpiritualNotebookBootstrapCubit cubit;

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    final notebookApi = MockCoreNotebookApi();
    when(notebookApi.getProfiles).thenAnswer((_) async => const []);
    when(
      () => supervisionApi.getCohorts(),
    ).thenAnswer((_) async => const [firstClass]);
    ServantRequestsFixtures.stubRequestsIn(
      supervisionApi,
      firstClass,
      linkRequests: [ServantRequestsFixtures.pendingLink],
    );
    cubit = SpiritualNotebookBootstrapCubit(
      notebookApi: notebookApi,
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => const CoreUserRole(
        isPriest: false,
        churchWide: {CoreServantPermission.view},
        byCohortRef: {},
      ),
    );
  });

  Future<List<LinkRequest>> lateLinks(Completer<List<LinkRequest>> answer) {
    when(
      () => supervisionApi.getLinkRequests(firstClass.id),
    ).thenAnswer((_) => answer.future);

    return answer.future;
  }

  group("SpiritualNotebookBootstrapCubit's bell", () {
    blocTest(
      'counts the waiting requests again',
      build: () => cubit,
      act: (cubit) async {
        await cubit.load();
        await pumpEventQueue();
        ServantRequestsFixtures.stubRequestsIn(supervisionApi, firstClass);
        await cubit.recountPendingRequests();
      },
      verify: (cubit) => expect(cubit.state.pendingRequestsCount, 0),
    );

    blocTest(
      'is lowered by what was decided',
      build: () => cubit,
      act: (cubit) async {
        await cubit.load();
        await pumpEventQueue();
        clearInteractions(supervisionApi);
        cubit.lowerOrRecountPendingRequests(1);
      },
      verify: (cubit) {
        expect(cubit.state.pendingRequestsCount, 0);
        verifyNever(() => supervisionApi.getLinkRequests(any()));
      },
    );

    blocTest(
      'is counted again when lowered while a count is on its way',
      build: () => cubit,
      act: (cubit) async {
        final answer = Completer<List<LinkRequest>>();
        lateLinks(answer).ignore();
        await cubit.load();
        ServantRequestsFixtures.stubRequestsIn(
          supervisionApi,
          firstClass,
          linkRequests: [
            ServantRequestsFixtures.pendingLink,
            ServantRequestsFixtures.joinedLink,
          ],
        );
        cubit.lowerOrRecountPendingRequests(1);
        await pumpEventQueue();
        answer.complete(const []);
      },
      verify: (cubit) => expect(cubit.state.pendingRequestsCount, 2),
    );

    for (final (name, set)
        in <(String, void Function(SpiritualNotebookBootstrapCubit))>[
          ('a later count', (cubit) => cubit.recountPendingRequests()),
          (
            'a number a screen set',
            (cubit) => cubit.setPendingRequestsCount(0),
          ),
        ]) {
      blocTest(
        'is not replaced by a count older than $name',
        build: () => cubit,
        act: (cubit) async {
          await cubit.load();
          await pumpEventQueue();
          final answer = Completer<List<LinkRequest>>();
          lateLinks(answer).ignore();
          final older = cubit.recountPendingRequests();
          ServantRequestsFixtures.stubRequestsIn(supervisionApi, firstClass);
          set(cubit);
          await pumpEventQueue();
          answer.complete([
            ServantRequestsFixtures.pendingLink,
            ServantRequestsFixtures.joinedLink,
          ]);
          await older;
        },
        verify: (cubit) => expect(cubit.state.pendingRequestsCount, 0),
      );
    }
  });
}
