import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_action_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/servant_requests_reads.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// The join and edit requests waiting in the classes it is given, the class
/// invite links the servant makes, and his decisions.
class ServantRequestsCubit extends Cubit<ServantRequestsState>
    with CoreWriteRunner<ServantRequestsState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  @override
  final Uuid uuid;
  List<CoreCohort> _cohorts = const [];

  // The invite links made on this screen, by class id: a new list of his
  // classes keeps them.
  Map<String, CohortInvite> _invites = const {};
  int _loadSeq = 0;

  // Told how many requests a decision took off the list.
  final void Function(int count)? _onDecided;

  // Told when how many a decision took off cannot be known.
  final VoidCallback? _onDecidedCountUnknown;

  CoreApiException? _unreportedFailure;
  StreamSubscription<List<CoreCohort>>? _cohortsSubscription;

  ServantRequestsCubit({
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    PersonDirectoryResolver? personResolver,
    this._onDecided,
    this._onDecidedCountUnknown,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _personResolver =
           personResolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
       super(const ServantRequestsLoading());

  /// Lists the requests of the classes [cohorts] gives, again each time it
  /// gives others, until closed.
  void followCohorts(Stream<List<CoreCohort>> cohorts) {
    unawaited(_cohortsSubscription?.cancel());
    _cohortsSubscription = cohorts.listen(
      (classes) => unawaited(load(classes)),
    );
  }

  Future<void> load(List<CoreCohort> cohorts) async {
    _cohorts = cohorts;
    emit(const ServantRequestsLoading());
    await _reload();
  }

  /// Lists the same classes' requests again, keeping the list shown
  /// meanwhile.
  Future<void> refresh() async {
    // A read now would bring back what is being decided.
    if (state is ServantRequestsSubmitting) return;
    if (state is! ServantRequestsLoaded) emit(const ServantRequestsLoading());
    await _reload();
  }

  Future<void> approveLink(LinkRequest request, {String? personRef}) => _decide(
    action: (ServantRequestsActionKind.approveLink, request.id),
    content: personRef,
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
    action: (ServantRequestsActionKind.rejectLink, request.id),
    content: null,
    write: (opId) =>
        _supervisionApi.rejectLinkRequest(requestId: request.id, opId: opId),
    apply: (loaded, _) => ServantRequestsActionDone.from(
      loaded.withoutLink(request.id),
      LinkRequestRejected(request.typedName),
    ),
  );

  /// «تمام، سيبه»: keeps a person who joined from the class link
  /// ([LinkRequest.joinedByLink]); the Core stops listing him.
  Future<void> keepJoined(LinkRequest request) => _decide(
    action: (ServantRequestsActionKind.keepJoined, request.id),
    content: null,
    write: (opId) =>
        _supervisionApi.approveLinkRequest(requestId: request.id, opId: opId),
    apply: (loaded, _) => ServantRequestsActionDone.from(
      loaded.withoutLink(request.id),
      JoinedByLinkKept(request.typedName),
    ),
  );

  /// «شيله من الفصل»: takes a person who joined from the class link out of
  /// the class, with the marks he made since.
  Future<void> removeJoined(LinkRequest request) => _decide(
    action: (ServantRequestsActionKind.removeJoined, request.id),
    content: null,
    write: (opId) =>
        _supervisionApi.rejectLinkRequest(requestId: request.id, opId: opId),
    apply: (loaded, _) => ServantRequestsActionDone.from(
      loaded.withoutLink(request.id),
      JoinedByLinkRemoved(request.typedName),
    ),
  );

  Future<void> approveEdit(EditRequest request) => _decide<EditRequest>(
    action: (ServantRequestsActionKind.approveEdit, request.id),
    content: null,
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
    action: (ServantRequestsActionKind.rejectEdit, request.id),
    content: reason,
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

  /// Confirms every provisional high-tier link in each class that has one,
  /// then lists the requests again: only the Core knows which ones it
  /// confirmed. Joins from the class link are never among them.
  Future<void> approveAllLinks() async {
    final current = state;
    if (current is! ServantRequestsLoaded ||
        current is ServantRequestsSubmitting) {
      return;
    }
    final loaded = ServantRequestsLoaded.from(current);
    final loadId = ++_loadSeq;
    emit(
      ServantRequestsSubmitting.from(
        loaded,
        action: (ServantRequestsActionKind.approveAllLinks, ''),
      ),
    );

    final (:approved, :failure, :isCountUnknown) = await _approveAllIn(
      loaded,
    );
    _tellDecided(approved, isCountUnknown: isCountUnknown);
    if (!_isSubmittingOn(loadId)) {
      _unreportedFailure = failure;
      _reportFailureIfListReady();

      return;
    }
    if (failure != null && approved == 0) {
      emit(ServantRequestsActionFailed.from(loaded, failure));

      return;
    }
    await _reload(
      report: (fresh) => failure == null
          ? ServantRequestsActionDone.from(
              fresh,
              LinkRequestsApprovedAll(approved),
            )
          : ServantRequestsActionFailed.from(fresh, failure),
    );
  }

  /// Makes a new invite link for [cohort]; it shows on the list's state.
  Future<void> createInvite(CoreCohort cohort) => _submit<CohortInvite>(
    action: (ServantRequestsActionKind.createInvite, cohort.id),
    content: null,
    write: (opId) =>
        _supervisionApi.createCohortInvite(cohortId: cohort.id, opId: opId),
    apply: (loaded, invite) {
      _invites = {..._invites, cohort.id: invite};

      return loaded.withInvite(cohort.id, invite);
    },
  );

  // Lists the requests of the classes shown, unless another load started
  // meanwhile; [report] then wraps the new list.
  Future<void> _reload({
    ServantRequestsLoaded Function(ServantRequestsLoaded fresh)? report,
  }) async {
    final loadId = ++_loadSeq;
    ServantRequestsState next;
    try {
      final waiting = await _supervisionApi.getRequestsIn(_cohorts);
      final loaded = ServantRequestsLoaded(
        linkRequests: waiting.linkRequests,
        editRequests: waiting.editRequests,
        directory: await _personResolver.resolveAll(
          waiting.editRequests.map((listed) => listed.request.personRef),
        ),
        invites: _invites,
      );
      next = report?.call(loaded) ?? loaded;
    } on CoreApiException catch (error) {
      next = ServantRequestsLoadFailed(error);
    }
    if (!isClosed && loadId == _loadSeq) emit(next);
    _reportFailureIfListReady();
  }

  // Sends approve-all to each class, each with its own `op_id`, and adds
  // up what they confirmed; the first failure is kept.
  Future<({int approved, CoreApiException? failure, bool isCountUnknown})>
  _approveAllIn(ServantRequestsLoaded loaded) async {
    int approved = 0;
    CoreApiException? failure;
    bool isCountUnknown = false;
    for (final cohort in loaded.cohortsToApproveAll) {
      // Noted where the write happens, which runs whether or not the cubit is
      // still open.
      await runCoreWrite<int>(
        action: (ServantRequestsActionKind.approveAllLinks, cohort.id),
        content: [
          for (final listed in loaded.linkRequests)
            if (listed.cohort == cohort &&
                listed.request.isApprovedByApproveAll)
              listed.request.id,
        ].sorted().join(','),
        write: (opId) async {
          try {
            final count = await _supervisionApi.approveAllLinkRequests(
              cohortId: cohort.id,
              opId: opId,
            );
            approved += count;

            return count;
          } on CoreApiException catch (error) {
            failure ??= error;
            isCountUnknown = isCountUnknown || _mayHaveDecided(error);
            rethrow;
          }
        },
        onSuccess: (_) => null,
        onFailure: (_) => null,
      );
    }

    return (
      approved: approved,
      failure: failure,
      isCountUnknown: isCountUnknown,
    );
  }

  // [_submit] for a decision on a request, then tells the owner.
  Future<void> _decide<T>({
    required ServantRequestsAction action,
    required Object? content,
    required Future<T> Function(String opId) write,
    required ServantRequestsLoaded? Function(
      ServantRequestsLoaded loaded,
      T result,
    )
    apply,
  }) async {
    final answered = await _submit<T>(
      action: action,
      write: write,
      apply: apply,
      content: content,
    );
    if (answered == null) return;
    final failure = answered.failure;
    _tellDecided(
      failure == null ? 1 : 0,
      isCountUnknown: failure != null && _mayHaveDecided(failure),
    );
  }

  // Sends one action on the shown list. A second waits until the first is
  // answered. A 409 (decided the other way meanwhile) or a 404 lists the
  // requests again. Gives back how the Core answered, or null when nothing
  // was sent.
  Future<({CoreApiException? failure})?> _submit<T>({
    required ServantRequestsAction action,
    required Object? content,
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
    final loadId = ++_loadSeq;
    emit(ServantRequestsSubmitting.from(loaded, action: action));
    CoreApiException? failure;
    bool shouldReload = false;
    await runCoreWrite<T>(
      action: action,
      content: content,
      write: (opId) async {
        try {
          return await write(opId);
        } on CoreApiException catch (error) {
          failure = error;
          rethrow;
        }
      },
      onSuccess: (result) =>
          _isSubmittingOn(loadId) ? apply(loaded, result) : null,
      onFailure: (error) {
        if (!_isSubmittingOn(loadId)) {
          _unreportedFailure = error;

          return null;
        }
        shouldReload =
            error is CoreConflictException || error is CoreNotFoundException;

        return ServantRequestsActionFailed.from(loaded, error);
      },
    );
    if (shouldReload) await _reload();
    _reportFailureIfListReady();

    return (failure: failure);
  }

  void _reportFailureIfListReady() {
    final error = _unreportedFailure;
    final current = state;
    if (error == null ||
        isClosed ||
        current is! ServantRequestsLoaded ||
        current is ServantRequestsSubmitting) {
      return;
    }
    _unreportedFailure = null;
    emit(ServantRequestsActionFailed.from(current, error));
  }

  // Whether the Core may have decided, or someone else had, so that only
  // counting again says how many wait.
  bool _mayHaveDecided(CoreApiException error) =>
      error.isAnswerLost ||
      error is CoreConflictException ||
      error is CoreNotFoundException;

  void _tellDecided(int decided, {required bool isCountUnknown}) {
    if (isCountUnknown) {
      _onDecidedCountUnknown?.call();
    } else if (decided > 0) {
      _onDecided?.call(decided);
    }
  }

  // Whether the action started on load [loadId] is still the one shown: a
  // list loaded meanwhile replaced it.
  bool _isSubmittingOn(int loadId) =>
      state is ServantRequestsSubmitting && loadId == _loadSeq;

  @override
  Future<void> close() {
    unawaited(_cohortsSubscription?.cancel());

    return super.close();
  }
}
