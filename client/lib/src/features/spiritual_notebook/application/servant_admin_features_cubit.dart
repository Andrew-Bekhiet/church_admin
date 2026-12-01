import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantAdminFeaturesCubit extends Cubit<ServantAdminFeaturesState> {
  static const String minIndependentStudyYearKey = 'min_independent_study_year';

  final CoreSupervisionApi _supervisionApi;
  final Uuid _uuid;
  int _requestSeq = 0;

  ServantAdminFeaturesCubit({
    required this._supervisionApi,
    this._uuid = const Uuid(),
  }) : super(const ServantAdminFeaturesState());

  Future<void> load() async {
    final requestId = ++_requestSeq;
    emit(
      state.copyWith(
        isLoading: true,
        isForbidden: false,
        errorMessage: () => null,
      ),
    );
    try {
      final results = await Future.wait([
        _supervisionApi.getAdminFeatures(),
        _supervisionApi.getAdminSetting(minIndependentStudyYearKey),
      ]);
      if (isClosed || requestId != _requestSeq) return;

      final table = results.first as AdminFeatureTable;
      final setting = results[1] as AdminSetting;
      emit(
        state.copyWith(
          isLoading: false,
          isForbidden: false,
          table: () => table,
          minIndependentStudyYear: () => setting.intValue,
        ),
      );
    } on CoreForbiddenException {
      if (isClosed || requestId != _requestSeq) return;
      emit(state.copyWith(isLoading: false, isForbidden: true));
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

  void setScope(String scope) {
    emit(state.copyWith(selectedScope: scope));
  }

  Future<void> toggleFeature({
    required AdminFeatureRow row,
    required String featureKey,
    required bool enabled,
  }) async {
    if (state.isSaving) return;
    emit(
      state.copyWith(
        isSaving: true,
        errorMessage: () => null,
        toastMessage: () => null,
      ),
    );
    try {
      await _supervisionApi.setAdminFeature(
        scope: row.scope,
        ref: row.ref,
        key: featureKey,
        opId: _uuid.v4(),
        enabled: enabled,
      );
      if (isClosed) return;

      final table = await _supervisionApi.getAdminFeatures();
      if (isClosed) return;

      final actionLabel = enabled ? 'تفعيل' : 'إيقاف';
      emit(
        state.copyWith(
          isSaving: false,
          table: () => table,
          toastMessage: () => 'تم $actionLabel الميزة لـ ${row.name}',
        ),
      );
    } on CoreForbiddenException {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, isForbidden: true));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> updateMinIndependentStudyYear(int studyYear) async {
    if (state.isSaving) return;
    emit(
      state.copyWith(
        isSaving: true,
        errorMessage: () => null,
        toastMessage: () => null,
      ),
    );
    try {
      final setting = await _supervisionApi.setAdminSetting(
        key: minIndependentStudyYearKey,
        opId: _uuid.v4(),
        value: studyYear,
      );
      if (isClosed) return;

      final updatedYear = setting.intValue ?? studyYear;
      emit(
        state.copyWith(
          isSaving: false,
          minIndependentStudyYear: () => updatedYear,
          toastMessage: () =>
              'تم تحديث الحد الأدنى لسنة الاستقلالية إلى '
              '${NotebookItemCatalog.studyYearLabel(updatedYear)}',
        ),
      );
    } on CoreForbiddenException {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, isForbidden: true));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }
}
