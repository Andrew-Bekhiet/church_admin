import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_requests_fixtures.dart';

void main() {
  const firstClass = ServantRequestsFixtures.firstClass;
  const secondClass = ServantRequestsFixtures.secondClass;
  const provisionalLink = ServantRequestsFixtures.provisionalLink;
  const pendingLink = ServantRequestsFixtures.pendingLink;
  const joinedLink = ServantRequestsFixtures.joinedLink;
  const firstEdit = ServantRequestsFixtures.firstEdit;

  late MockCoreSupervisionApi supervisionApi;
  late MockPersonDirectoryResolver personResolver;
  late List<int?> decided;

  ServantRequestsCubit buildCubit() => ServantRequestsCubit(
    supervisionApi: supervisionApi,
    personResolver: personResolver,
    onDecided: decided.add,
  );

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    decided = [];
    supervisionApi = MockCoreSupervisionApi();
    personResolver = MockPersonDirectoryResolver();
    when(
      () => personResolver.resolveAll(any()),
    ).thenAnswer((_) async => const {});
    ServantRequestsFixtures.stubRequestsIn(
      supervisionApi,
      firstClass,
      linkRequests: [provisionalLink, pendingLink, joinedLink],
      editRequests: [firstEdit],
    );
    when(
      () => supervisionApi.approveLinkRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
        personRef: any(named: 'personRef'),
      ),
    ).thenAnswer((_) async => pendingLink);
    when(
      () => supervisionApi.rejectLinkRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
      ),
    ).thenAnswer((_) async => pendingLink);
    when(
      () => supervisionApi.approveEditRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
      ),
    ).thenAnswer((_) async => firstEdit);
    when(
      () => supervisionApi.rejectEditRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async => firstEdit);
    when(
      () => supervisionApi.approveAllLinkRequests(
        cohortId: any(named: 'cohortId'),
        opId: any(named: 'opId'),
      ),
    ).thenAnswer((_) async => 3);
    when(
      () => supervisionApi.createCohortInvite(
        cohortId: any(named: 'cohortId'),
        opId: any(named: 'opId'),
      ),
    ).thenAnswer((_) async => const CohortInvite(token: 'invite-token-1'));
  });

  group('ServantRequestsCubit tells its owner of a decision', () {
    for (final (name, decide)
        in <(String, Future<void> Function(ServantRequestsCubit cubit))>[
          ('approving a link', (cubit) => cubit.approveLink(pendingLink)),
          ('rejecting a link', (cubit) => cubit.rejectLink(pendingLink)),
          ('keeping who joined', (cubit) => cubit.keepJoined(joinedLink)),
          ('removing who joined', (cubit) => cubit.removeJoined(joinedLink)),
          ('approving an edit', (cubit) => cubit.approveEdit(firstEdit)),
          ('rejecting an edit', (cubit) => cubit.rejectEdit(firstEdit)),
          ('approving all', (cubit) => cubit.approveAllLinks()),
        ]) {
      test('once $name is answered', () async {
        final cubit = buildCubit();
        addTearDown(cubit.close);
        await cubit.load([firstClass]);

        await decide(cubit);

        // Approve-all takes off as many as the Core says it confirmed.
        expect(decided, [if (name == 'approving all') 3 else 1]);
      });
    }

    test('not when an invite link is made', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.load([firstClass]);

      await cubit.createInvite(firstClass);

      expect(decided, isEmpty);
    });

    test('even when the list was loaded again before the answer', () async {
      final answer = Completer<LinkRequest>();
      when(
        () => supervisionApi.rejectLinkRequest(
          requestId: pendingLink.id,
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) => answer.future);
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.load([firstClass]);

      final deciding = cubit.rejectLink(pendingLink);
      await cubit.load([]);
      expect(decided, isEmpty);
      answer.complete(pendingLink);
      await deciding;

      expect(decided, [1]);
    });

    for (final (name, error, told) in <(String, CoreApiException, List<int?>)>[
      (
        'cannot say after a lost answer',
        const CoreNetworkException(message: 'Offline'),
        [null],
      ),
      (
        'cannot say after a conflict',
        const CoreConflictException(message: 'Decided'),
        [null],
      ),
      (
        'cannot say after the request is not found',
        const CoreNotFoundException(message: 'Gone'),
        [null],
      ),
      (
        'cannot say after a server failure',
        const CoreServerException(code: 'internal', message: 'Down'),
        [null],
      ),
      (
        'says nothing was decided after a refusal',
        const CoreForbiddenException(message: 'No'),
        [],
      ),
    ]) {
      test(name, () async {
        when(
          () => supervisionApi.rejectLinkRequest(
            requestId: pendingLink.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => throw error);
        final cubit = buildCubit();
        addTearDown(cubit.close);
        await cubit.load([firstClass]);

        await cubit.rejectLink(pendingLink);

        expect(decided, told);
      });
    }
  });

  group('ServantRequestsCubit hears the answer of a decision', () {
    const lost = CoreNetworkException(message: 'Offline');
    late Completer<LinkRequest> rejection;
    late Completer<int> approval;

    setUp(() {
      rejection = Completer();
      approval = Completer();
      when(
        () => supervisionApi.rejectLinkRequest(
          requestId: pendingLink.id,
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) => rejection.future);
      when(
        () => supervisionApi.approveAllLinkRequests(
          cohortId: any(named: 'cohortId'),
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) => approval.future);
    });

    Future<ServantRequestsCubit> loadedCubit() async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.load([firstClass]);

      return cubit;
    }

    for (final (name, error, told) in <(String, CoreApiException, List<int?>)>[
      ('a lost answer', lost, [null]),
      ('a refusal', const CoreForbiddenException(message: 'No'), []),
    ]) {
      test('$name that comes after the page is left', () async {
        final cubit = await loadedCubit();

        final deciding = cubit.rejectLink(pendingLink);
        await cubit.close();
        rejection.completeError(error);
        await deciding;

        expect(decided, told);
      });
    }

    test('approve-all answered after the page is left', () async {
      final cubit = await loadedCubit();

      final deciding = cubit.approveAllLinks();
      await cubit.close();
      approval.complete(3);
      await deciding;

      expect(decided, [3]);
    });

    test('approve-all whose answer is lost', () async {
      final cubit = await loadedCubit();

      final deciding = cubit.approveAllLinks();
      approval.completeError(lost);
      await deciding;

      expect(decided, [null]);
    });

    for (final (name, decide, fail)
        in <
          (String, Future<void> Function(ServantRequestsCubit), void Function())
        >[
          (
            'a decision',
            (cubit) => cubit.rejectLink(pendingLink),
            () => rejection.completeError(lost),
          ),
          (
            'approve-all',
            (cubit) => cubit.approveAllLinks(),
            () => approval.completeError(lost),
          ),
        ]) {
      test('$name that fails while the next class loads is said once its list '
          'is there', () async {
        final links = Completer<List<LinkRequest>>();
        ServantRequestsFixtures.stubRequestsIn(supervisionApi, secondClass);
        when(
          () => supervisionApi.getLinkRequests(secondClass.id),
        ).thenAnswer((_) => links.future);
        final cubit = await loadedCubit();

        final deciding = decide(cubit);
        final loading = cubit.load([secondClass]);
        fail();
        await deciding;
        links.complete(const []);
        await loading;

        expect(cubit.state, isA<ServantRequestsActionFailed>());
      });
    }

    for (final (name, read) in [
      ('already on its way', true),
      ('asked for meanwhile', false),
    ]) {
      test('a decision is kept over a read $name', () async {
        final cubit = await loadedCubit();

        final earlier = read ? cubit.refresh() : null;
        final deciding = cubit.rejectLink(pendingLink);
        await (earlier ?? cubit.refresh());
        rejection.complete(pendingLink);
        await deciding;

        expect(cubit.state, isA<ServantRequestsActionDone>());
      });

      test('approve-all is kept over a read $name', () async {
        final cubit = await loadedCubit();

        final earlier = read ? cubit.refresh() : null;
        final deciding = cubit.approveAllLinks();
        await (earlier ?? cubit.refresh());
        approval.complete(3);
        await deciding;

        expect(cubit.state, isA<ServantRequestsActionDone>());
      });
    }
  });

  test('a rejection sent again with its first reason, after another was tried, '
      'takes a new op_id', () async {
    when(
      () => supervisionApi.rejectEditRequest(
        requestId: firstEdit.id,
        opId: any(named: 'opId'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer(
      (_) async => throw const CoreNetworkException(message: 'Offline'),
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load([firstClass]);

    for (final reason in ['الأول', 'التاني', 'الأول']) {
      await cubit.rejectEdit(firstEdit, reason: reason);
    }

    final opIds = verify(
      () => supervisionApi.rejectEditRequest(
        requestId: firstEdit.id,
        opId: captureAny(named: 'opId'),
        reason: any(named: 'reason'),
      ),
    ).captured;
    expect(opIds.toSet(), hasLength(3));
  });
}
