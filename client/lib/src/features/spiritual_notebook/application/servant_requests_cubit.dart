import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantRequestsCubit extends Cubit<ServantRequestsState> {
  final CoreSupervisionApi _supervisionApi;
  final Uuid _uuid;
  int _requestSeq = 0;
  bool _isCreatingInvite = false;

  ServantRequestsCubit({
    required this._supervisionApi,
    this._uuid = const Uuid(),
  }) : super(const ServantRequestsState());

  Future<void> loadCohort(String cohortId) async {
    final requestId = ++_requestSeq;
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final results = await Future.wait([
        _supervisionApi.getLinkRequests(cohortId),
        _supervisionApi.getEditRequests(cohortId),
      ]);
      if (isClosed || requestId != _requestSeq) return;

      emit(
        state.copyWith(
          isLoading: false,
          linkRequests: results.first as List<LinkRequest>,
          editRequests: results[1] as List<EditRequest>,
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed || requestId != _requestSeq) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> approveLink(
    LinkRequest request, {
    String? personRef,
  }) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, toastMessage: () => null));
    try {
      await _supervisionApi.approveLinkRequest(
        requestId: request.id,
        opId: _uuid.v4(),
        personRef: personRef,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          isSubmitting: false,
          linkRequests: state.linkRequests
              .where((r) => r.id != request.id)
              .toList(),
          toastMessage: () => 'تم قبول طلب ${request.typedName}',
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> rejectLink(LinkRequest request) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, toastMessage: () => null));
    try {
      await _supervisionApi.rejectLinkRequest(
        requestId: request.id,
        opId: _uuid.v4(),
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          isSubmitting: false,
          linkRequests: state.linkRequests
              .where((r) => r.id != request.id)
              .toList(),
          toastMessage: () => 'تم رفض طلب ${request.typedName}',
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> approveAllLinks(String cohortId) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, toastMessage: () => null));
    try {
      final count = await _supervisionApi.approveAllLinkRequests(
        cohortId: cohortId,
        opId: _uuid.v4(),
      );
      if (isClosed) return;

      await loadCohort(cohortId);
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          toastMessage: () => 'تم تأكيد $count طلب تلقائياً',
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> approveEdit(EditRequest request) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, toastMessage: () => null));
    try {
      await _supervisionApi.approveEditRequest(
        requestId: request.id,
        opId: _uuid.v4(),
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          isSubmitting: false,
          editRequests: state.editRequests
              .where((r) => r.id != request.id)
              .toList(),
          toastMessage: () => 'تمت الموافقة على تعديل ${request.displayName}',
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> rejectEdit(EditRequest request, {String? reason}) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, toastMessage: () => null));
    try {
      await _supervisionApi.rejectEditRequest(
        requestId: request.id,
        opId: _uuid.v4(),
        reason: reason,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          isSubmitting: false,
          editRequests: state.editRequests
              .where((r) => r.id != request.id)
              .toList(),
          toastMessage: () => 'تم رفض تعديل ${request.displayName}',
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<CohortInvite?> createInvite(String cohortId) async {
    if (_isCreatingInvite) return null;
    _isCreatingInvite = true;
    try {
      return await _supervisionApi.createCohortInvite(
        cohortId: cohortId,
        opId: _uuid.v4(),
      );
    } on CoreApiException catch (exception) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: () => exception.userMessage));
      }

      return null;
    } finally {
      _isCreatingInvite = false;
    }
  }
}
