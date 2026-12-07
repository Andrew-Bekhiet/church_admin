import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// The link and edit requests of the shown cohort, and the servant's
/// decisions on them (church-admin.md §A9, §A10).
class ServantRequestsCubit extends Cubit<ServantRequestsState>
    with CoreWriteRunner<ServantRequestsState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  @override
  final Uuid uuid;
  int _loadSeq = 0;
  StreamSubscription<CoreCohort>? _cohortsSubscription;

  ServantRequestsCubit({
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    PersonDirectoryResolver? personResolver,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _personResolver =
           personResolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
       super(const ServantRequestsLoading());

  /// Loads the requests of each cohort [cohorts] gives, until closed; a servants cohort has none.
  void followCohorts(Stream<CoreCohort> cohorts) {
    unawaited(_cohortsSubscription?.cancel());
    _cohortsSubscription = cohorts
        .where((cohort) => !cohort.isServantsCohort)
        .listen(
          (cohort) => unawaited(loadCohort(cohort.id)),
        );
  }

  Future<void> loadCohort(String cohortId) async {
    emit(const ServantRequestsLoading());
    await _reload(cohortId);
  }

  Future<void> approveLink(LinkRequest request, {String? personRef}) => _decide(
    action: (#approveLink, request.id, personRef),
    write: (opId) => _supervisionApi.approveLinkRequest(
      requestId: request.id,
      opId: opId,
      personRef: personRef,
    ),
    apply: (loaded, _) => ServantRequestsActionDone.from(
      loaded.withoutLink(request.id),
      LinkRequestApproved(request.typedName),
    ),
  );

  Future<void> rejectLink(LinkRequest request) => _decide(
    action: (#rejectLink, request.id),
    write: (opId) =>
        _supervisionApi.rejectLinkRequest(requestId: request.id, opId: opId),
    apply: (loaded, _) => ServantRequestsActionDone.from(
      loaded.withoutLink(request.id),
      LinkRequestRejected(request.typedName),
    ),
  );

  Future<void> approveEdit(EditRequest request) => _decide<EditRequest>(
    action: (#approveEdit, request.id),
    write: (opId) =>
        _supervisionApi.approveEditRequest(requestId: request.id, opId: opId),
    apply: (loaded, approved) => ServantRequestsActionDone.from(
      loaded.withoutEdit(request.id),
      EditRequestApproved(
        request.displayName,
        waitsForChurchAdmin: approved.waitsForChurchAdmin,
      ),
    ),
  );

  Future<void> rejectEdit(EditRequest request, {String? reason}) => _decide(
    action: (#rejectEdit, request.id, reason),
    write: (opId) => _supervisionApi.rejectEditRequest(
      requestId: request.id,
      opId: opId,
      reason: reason,
    ),
    apply: (loaded, _) => ServantRequestsActionDone.from(
      loaded.withoutEdit(request.id),
      EditRequestRejected(request.displayName),
    ),
  );

  /// Confirms every provisional high-tier link, then lists the requests
  /// again: only the Core knows which ones it confirmed.
  Future<void> approveAllLinks() async {
    final current = state;
    if (current is! ServantRequestsLoaded) return;
    final cohortId = current.cohortId;

    final count = await _decide<int>(
      action: (#approveAllLinks, cohortId),
      write: (opId) => _supervisionApi.approveAllLinkRequests(
        cohortId: cohortId,
        opId: opId,
      ),
      apply: (_, _) => null,
    );
    if (count != null) {
      await _reload(cohortId, outcome: LinkRequestsApprovedAll(count));
    }
  }

  /// Makes a new class invite link; it comes as a [CohortInviteCreated]
  /// outcome.
  Future<void> createInvite() async {
    final current = state;
    if (current is! ServantRequestsLoaded) return;
    final cohortId = current.cohortId;

    await _decide(
      action: (#createInvite, cohortId),
      write: (opId) =>
          _supervisionApi.createCohortInvite(cohortId: cohortId, opId: opId),
      apply: (loaded, invite) =>
          ServantRequestsActionDone.from(loaded, CohortInviteCreated(invite)),
    );
  }

  /// Lists [cohortId]'s requests, unless another load started meanwhile;
  /// [outcome] is then reported with the new list.
  Future<void> _reload(
    String cohortId, {
    ServantRequestsOutcome? outcome,
  }) async {
    final loadId = ++_loadSeq;
    ServantRequestsState next;
    try {
      final (linkRequests, editRequests) = await (
        _supervisionApi.getLinkRequests(cohortId),
        _supervisionApi.getEditRequests(cohortId),
      ).waitRethrowingFirstError();
      final loaded = ServantRequestsLoaded(
        cohortId: cohortId,
        linkRequests: linkRequests,
        editRequests: editRequests,
        directory: await _personResolver.resolveAll(
          editRequests.map((r) => r.personRef),
        ),
      );
      next = outcome == null
          ? loaded
          : ServantRequestsActionDone.from(loaded, outcome);
    } on CoreApiException catch (error) {
      next = ServantRequestsLoadFailed(error);
    }
    if (!isClosed && loadId == _loadSeq) emit(next);
  }

  /// Runs one action on the shown list and gives back the Core's answer, or
  /// null when it failed or the servant moved to another cohort meanwhile.
  /// A second action waits until the first is answered. A 409 (decided the
  /// other way meanwhile) or a 404 lists the requests again
  /// (church-admin.md §A17).
  Future<T?> _decide<T>({
    required Object action,
    required Future<T> Function(String opId) write,
    required ServantRequestsLoaded? Function(
      ServantRequestsLoaded loaded,
      T result,
    )
    apply,
  }) async {
    final current = state;
    if (current is! ServantRequestsLoaded ||
        current is ServantRequestsSubmitting) {
      return null;
    }
    final loaded = ServantRequestsLoaded.from(current);
    emit(ServantRequestsSubmitting.from(loaded));
    T? answer;
    bool shouldReload = false;
    await runCoreWrite<T>(
      action: action,
      write: write,
      onSuccess: (result) {
        if (!_isSubmittingOn(loaded.cohortId)) return null;
        answer = result;

        return apply(loaded, result);
      },
      onFailure: (error) {
        if (!_isSubmittingOn(loaded.cohortId)) return null;
        shouldReload =
            error is CoreConflictException || error is CoreNotFoundException;

        return ServantRequestsActionFailed.from(loaded, error);
      },
    );
    if (shouldReload) await _reload(loaded.cohortId);

    return answer;
  }

  /// Whether the action started on [cohortId] is still the one shown: a
  /// cohort picked meanwhile replaced it.
  bool _isSubmittingOn(String cohortId) => switch (state) {
    ServantRequestsSubmitting(cohortId: final shown) => shown == cohortId,
    _ => false,
  };

  @override
  Future<void> close() {
    unawaited(_cohortsSubscription?.cancel());

    return super.close();
  }
}
