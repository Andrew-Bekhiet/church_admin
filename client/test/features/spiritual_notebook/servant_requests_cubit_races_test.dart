import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  group('ServantRequestsCubit races and retries', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    late Completer<int> pendingApproveAll;
    late Completer<List<LinkRequest>> pendingLinks;

    const firstLink = LinkRequest(
      id: 'link-1',
      state: LinkRequestState.provisional,
      tier: LinkRequestTier.high,
      twin: false,
      source: LinkRequestSource.join,
      typedName: 'ماركو مينا',
      held: [],
    );
    const secondLink = LinkRequest(
      id: 'link-2',
      state: LinkRequestState.pending,
      tier: LinkRequestTier.medium,
      twin: false,
      source: LinkRequestSource.join,
      typedName: 'مريم جرجس',
      held: [],
    );
    const firstEdit = EditRequest(
      id: 'edit-1',
      personRef: 'person-1',
      displayName: 'كيرلس بولس',
      state: 'pending',
      changes: {EditRequestField.phone: '+201200000000'},
      current: {EditRequestField.phone: null},
    );
    const conflict = CoreConflictException(message: 'decided');

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      pendingApproveAll = Completer();
      pendingLinks = Completer();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a second decision while the first is on its way sends nothing',
      build: () {
        when(
          () => supervisionApi.approveLinkRequest(
            requestId: any(named: 'requestId'),
            opId: any(named: 'opId'),
            personRef: any(named: 'personRef'),
          ),
        ).thenAnswer((_) => Completer<LinkRequest>().future);

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [firstLink, secondLink],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) {
        unawaited(cubit.approveLink(firstLink));
        unawaited(cubit.approveLink(secondLink));
      },
      verify: (_) => verifyNever(
        () => supervisionApi.approveLinkRequest(
          requestId: secondLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'retrying a decision whose answer was lost sends the same op_id',
      build: () {
        int calls = 0;
        when(
          () => supervisionApi.approveEditRequest(
            requestId: firstEdit.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async {
          calls++;
          if (calls == 1) throw const CoreNetworkException(message: 'offline');

          return firstEdit;
        });

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [],
        editRequests: [firstEdit],
        directory: {},
      ),
      act: (cubit) async {
        await cubit.approveEdit(firstEdit);
        await cubit.approveEdit(firstEdit);
      },
      verify: (_) {
        final opIds = verify(
          () => supervisionApi.approveEditRequest(
            requestId: firstEdit.id,
            opId: captureAny(named: 'opId'),
          ),
        ).captured;
        expect(opIds.toSet(), hasLength(1));
      },
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a request decided the other way meanwhile (409) lists the requests again',
      build: () {
        when(
          () => supervisionApi.rejectLinkRequest(
            requestId: firstLink.id,
            opId: any(named: 'opId'),
          ),
        ).thenThrow(conflict);
        when(
          () => supervisionApi.getLinkRequests('class-a'),
        ).thenAnswer((_) async => const [secondLink]);
        when(
          () => supervisionApi.getEditRequests('class-a'),
        ).thenAnswer((_) async => const []);

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [firstLink, secondLink],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) => cubit.rejectLink(firstLink),
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          cohortId: 'class-a',
          linkRequests: [secondLink],
          editRequests: [],
          directory: {},
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'an approve-all answered after another cohort was picked leaves that '
      "cohort's requests shown",
      build: () {
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: 'class-a',
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) => pendingApproveAll.future);
        when(
          () => supervisionApi.getLinkRequests('class-b'),
        ).thenAnswer((_) async => const [secondLink]);
        when(
          () => supervisionApi.getEditRequests('class-b'),
        ).thenAnswer((_) async => const []);
        when(
          () => supervisionApi.getLinkRequests('class-a'),
        ).thenAnswer((_) async => const [firstLink]);
        when(
          () => supervisionApi.getEditRequests('class-a'),
        ).thenAnswer((_) async => const []);

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [firstLink],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) async {
        final approving = cubit.approveAllLinks();
        await cubit.loadCohort('class-b');
        pendingApproveAll.complete(1);
        await approving;
      },
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          cohortId: 'class-b',
          linkRequests: [secondLink],
          editRequests: [],
          directory: {},
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a slower answer for the cohort shown before is dropped',
      build: () {
        when(
          () => supervisionApi.getLinkRequests('class-a'),
        ).thenAnswer((_) => pendingLinks.future);
        when(
          () => supervisionApi.getEditRequests('class-a'),
        ).thenAnswer((_) async => const []);
        when(
          () => supervisionApi.getLinkRequests('class-b'),
        ).thenAnswer((_) async => const [secondLink]);
        when(
          () => supervisionApi.getEditRequests('class-b'),
        ).thenAnswer((_) async => const []);

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      act: (cubit) async {
        final first = cubit.loadCohort('class-a');
        await cubit.loadCohort('class-b');
        pendingLinks.complete(const [firstLink]);
        await first;
      },
      verify: (cubit) => expect(
        cubit.state,
        const ServantRequestsLoaded(
          cohortId: 'class-b',
          linkRequests: [secondLink],
          editRequests: [],
          directory: {},
        ),
      ),
    );
  });
}
