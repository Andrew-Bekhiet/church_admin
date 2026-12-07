import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  group('ServantRequestsCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;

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
    const secondEdit = EditRequest(
      id: 'edit-2',
      personRef: 'person-2',
      displayName: 'دميانة عادل',
      state: 'pending',
      changes: {EditRequestField.birthDate: '2012-05-01'},
      current: {EditRequestField.birthDate: '2012-05-02'},
    );

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'loading a cohort lists its requests with Church Admin records of the '
      'edit requesters',
      build: () {
        final requester = ResolvedPersonInfo(
          personRef: firstEdit.personRef,
          displayName: firstEdit.displayName,
          phone: '+201211111111',
        );
        when(
          () => supervisionApi.getLinkRequests('class-a'),
        ).thenAnswer((_) async => const [firstLink]);
        when(
          () => supervisionApi.getEditRequests('class-a'),
        ).thenAnswer((_) async => const [firstEdit]);
        when(
          () => personResolver.resolveAll(any()),
        ).thenAnswer((_) async => {requester.personRef: requester});

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      act: (cubit) => cubit.loadCohort('class-a'),
      skip: 1,
      expect: () => [
        ServantRequestsLoaded(
          cohortId: 'class-a',
          linkRequests: const [firstLink],
          editRequests: const [firstEdit],
          directory: {
            firstEdit.personRef: ResolvedPersonInfo(
              personRef: firstEdit.personRef,
              displayName: firstEdit.displayName,
              phone: '+201211111111',
            ),
          },
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving a link request takes it off the list and reports it',
      build: () {
        when(
          () => supervisionApi.approveLinkRequest(
            requestId: firstLink.id,
            opId: any(named: 'opId'),
            personRef: any(named: 'personRef'),
          ),
        ).thenAnswer((_) async => firstLink);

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
      act: (cubit) => cubit.approveLink(firstLink),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            cohortId: 'class-a',
            linkRequests: [secondLink],
            editRequests: [],
            directory: {},
          ),
          LinkRequestApproved(firstLink.typedName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'rejecting an edit request sends the reason, takes it off the list and '
      'reports it',
      build: () {
        when(
          () => supervisionApi.rejectEditRequest(
            requestId: secondEdit.id,
            opId: any(named: 'opId'),
            reason: 'كلمني الأول',
          ),
        ).thenAnswer((_) async => secondEdit);

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [],
        editRequests: [firstEdit, secondEdit],
        directory: {},
      ),
      act: (cubit) => cubit.rejectEdit(secondEdit, reason: 'كلمني الأول'),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            cohortId: 'class-a',
            linkRequests: [],
            editRequests: [firstEdit],
            directory: {},
          ),
          EditRequestRejected(secondEdit.displayName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving the edit of a Church Admin person says the change waits for '
      'Church Admin',
      build: () {
        when(
          () => supervisionApi.approveEditRequest(
            requestId: firstEdit.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer(
          (_) async => const EditRequest(
            id: 'edit-1',
            personRef: 'person-1',
            displayName: 'كيرلس بولس',
            state: 'approved',
            changes: {EditRequestField.phone: '+201200000000'},
            current: {EditRequestField.phone: null},
            appliedIn: 'church_admin',
          ),
        );

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [],
        editRequests: [firstEdit, secondEdit],
        directory: {},
      ),
      act: (cubit) => cubit.approveEdit(firstEdit),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            cohortId: 'class-a',
            linkRequests: [],
            editRequests: [secondEdit],
            directory: {},
          ),
          EditRequestApproved(
            firstEdit.displayName,
            waitsForChurchAdmin: true,
          ),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving the edit of a person who joined from the app says it is done',
      build: () {
        when(
          () => supervisionApi.approveEditRequest(
            requestId: secondEdit.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer(
          (_) async => const EditRequest(
            id: 'edit-2',
            personRef: 'person-2',
            displayName: 'دميانة عادل',
            state: 'approved',
            changes: {EditRequestField.birthDate: '2012-05-01'},
            current: {EditRequestField.birthDate: '2012-05-01'},
            appliedIn: 'core',
          ),
        );

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [],
        editRequests: [secondEdit],
        directory: {},
      ),
      act: (cubit) => cubit.approveEdit(secondEdit),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            cohortId: 'class-a',
            linkRequests: [],
            editRequests: [],
            directory: {},
          ),
          EditRequestApproved(secondEdit.displayName),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a failed approval keeps the request on the list and reports the failure',
      build: () {
        when(
          () => supervisionApi.approveLinkRequest(
            requestId: firstLink.id,
            opId: any(named: 'opId'),
            personRef: any(named: 'personRef'),
          ),
        ).thenThrow(const CoreServerException(code: 'internal', message: ''));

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
      act: (cubit) => cubit.approveLink(firstLink),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionFailed.from(
          const ServantRequestsLoaded(
            cohortId: 'class-a',
            linkRequests: [firstLink],
            editRequests: [],
            directory: {},
          ),
          const CoreServerException(code: 'internal', message: ''),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approve-all reports how many it confirmed on the refreshed list',
      build: () {
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: 'class-a',
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => 1);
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
      act: (cubit) => cubit.approveAllLinks(),
      verify: (cubit) => expect(
        cubit.state,
        ServantRequestsActionDone.from(
          const ServantRequestsLoaded(
            cohortId: 'class-a',
            linkRequests: [secondLink],
            editRequests: [],
            directory: {},
          ),
          const LinkRequestsApprovedAll(1),
        ),
      ),
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'a new class invite comes as an outcome to show',
      build: () {
        final invite = CohortInvite(
          token: 'token-1',
          expiresAt: DateTime.utc(2026, 12, 31),
        );
        when(
          () => supervisionApi.createCohortInvite(
            cohortId: 'class-a',
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => invite);

        return ServantRequestsCubit(
          supervisionApi: supervisionApi,
          personResolver: personResolver,
        );
      },
      seed: () => const ServantRequestsLoaded(
        cohortId: 'class-a',
        linkRequests: [],
        editRequests: [],
        directory: {},
      ),
      act: (cubit) => cubit.createInvite(),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantRequestsActionDone>().having(
          (done) => done.outcome,
          'outcome',
          CohortInviteCreated(
            CohortInvite(
              token: 'token-1',
              expiresAt: DateTime.utc(2026, 12, 31),
            ),
          ),
        ),
      ),
    );
  });
}
