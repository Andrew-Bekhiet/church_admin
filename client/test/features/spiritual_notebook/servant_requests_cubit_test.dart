import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantRequestsCubit', () {
    late MockCoreSupervisionApi supervisionApi;

    const firstLink = LinkRequest(
      id: 'link-1',
      state: 'provisional',
      tier: 'high',
      twin: false,
      source: 'join',
      typedName: 'ماركو مينا',
      held: [],
    );
    const secondLink = LinkRequest(
      id: 'link-2',
      state: 'pending',
      tier: 'medium',
      twin: false,
      source: 'join',
      typedName: 'مريم جرجس',
      held: [],
    );
    const firstEdit = EditRequest(
      id: 'edit-1',
      personRef: 'person-1',
      displayName: 'كيرلس بولس',
      state: 'pending',
      changes: {'phone': '01200000000'},
      current: {'phone': '01211111111'},
    );
    const secondEdit = EditRequest(
      id: 'edit-2',
      personRef: 'person-2',
      displayName: 'دميانة عادل',
      state: 'pending',
      changes: {'birth_date': '2012-05-01'},
      current: {'birth_date': '2012-05-02'},
    );

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
    });

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving a link request removes it from state and sets a toast message',
      build: () {
        when(
          () => supervisionApi.approveLinkRequest(
            requestId: firstLink.id,
            opId: any(named: 'opId'),
            personRef: any(named: 'personRef'),
          ),
        ).thenAnswer((_) async => firstLink);

        return ServantRequestsCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantRequestsState(
        linkRequests: [firstLink, secondLink],
      ),
      act: (cubit) => cubit.approveLink(firstLink),
      expect: () => [
        const ServantRequestsState(
          isSubmitting: true,
          linkRequests: [firstLink, secondLink],
        ),
        ServantRequestsState(
          linkRequests: const [secondLink],
          toastMessage: 'تم قبول طلب ${firstLink.typedName}',
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'rejecting a link request removes it from state and sets a toast message',
      build: () {
        when(
          () => supervisionApi.rejectLinkRequest(
            requestId: secondLink.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => secondLink);

        return ServantRequestsCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantRequestsState(
        linkRequests: [firstLink, secondLink],
      ),
      act: (cubit) => cubit.rejectLink(secondLink),
      expect: () => [
        const ServantRequestsState(
          isSubmitting: true,
          linkRequests: [firstLink, secondLink],
        ),
        ServantRequestsState(
          linkRequests: const [firstLink],
          toastMessage: 'تم رفض طلب ${secondLink.typedName}',
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving an edit request removes it from state and sets a toast message',
      build: () {
        when(
          () => supervisionApi.approveEditRequest(
            requestId: firstEdit.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => firstEdit);

        return ServantRequestsCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantRequestsState(
        editRequests: [firstEdit, secondEdit],
      ),
      act: (cubit) => cubit.approveEdit(firstEdit),
      expect: () => [
        const ServantRequestsState(
          isSubmitting: true,
          editRequests: [firstEdit, secondEdit],
        ),
        ServantRequestsState(
          editRequests: const [secondEdit],
          toastMessage: 'تمت الموافقة على تعديل ${firstEdit.displayName}',
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'rejecting an edit request removes it from state and sets a toast message',
      build: () {
        when(
          () => supervisionApi.rejectEditRequest(
            requestId: secondEdit.id,
            opId: any(named: 'opId'),
            reason: any(named: 'reason'),
          ),
        ).thenAnswer((_) async => secondEdit);

        return ServantRequestsCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantRequestsState(
        editRequests: [firstEdit, secondEdit],
      ),
      act: (cubit) => cubit.rejectEdit(secondEdit, reason: 'بيانات غير دقيقة'),
      expect: () => [
        const ServantRequestsState(
          isSubmitting: true,
          editRequests: [firstEdit, secondEdit],
        ),
        ServantRequestsState(
          editRequests: const [firstEdit],
          toastMessage: 'تم رفض تعديل ${secondEdit.displayName}',
        ),
      ],
    );

    blocTest<ServantRequestsCubit, ServantRequestsState>(
      'approving all links calls the batch endpoint and refreshes cohort requests',
      build: () {
        when(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => 2);
        when(
          () => supervisionApi.getLinkRequests('cohort-1'),
        ).thenAnswer((_) async => const [secondLink]);
        when(
          () => supervisionApi.getEditRequests('cohort-1'),
        ).thenAnswer((_) async => const [firstEdit]);

        return ServantRequestsCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantRequestsState(
        linkRequests: [firstLink, secondLink],
      ),
      act: (cubit) => cubit.approveAllLinks('cohort-1'),
      expect: () => const [
        ServantRequestsState(
          isSubmitting: true,
          linkRequests: [firstLink, secondLink],
        ),
        ServantRequestsState(
          isLoading: true,
          isSubmitting: true,
          linkRequests: [firstLink, secondLink],
        ),
        ServantRequestsState(
          isSubmitting: true,
          linkRequests: [secondLink],
          editRequests: [firstEdit],
        ),
        ServantRequestsState(
          linkRequests: [secondLink],
          editRequests: [firstEdit],
          toastMessage: 'تم تأكيد 2 طلب تلقائياً',
        ),
      ],
      verify: (_) {
        verify(
          () => supervisionApi.approveAllLinkRequests(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
          ),
        ).called(1);
      },
    );
  });
}
