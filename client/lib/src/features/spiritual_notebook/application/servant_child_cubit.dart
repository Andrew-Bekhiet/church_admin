import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantChildCubit extends Cubit<ServantChildState> {
  final CoreSupervisionApi _supervisionApi;
  final Uuid _uuid;

  ServantChildCubit({
    required CoreSupervisionApi supervisionApi,
    Uuid uuid = const Uuid(),
  }) : _supervisionApi = supervisionApi,
       _uuid = uuid,
       super(const ServantChildState());

  Future<void> loadPerson(String personRef) async {
    emit(
      state.copyWith(
        isLoading: true,
        personNotSynced: false,
        featureDisabled: false,
        errorMessage: () => null,
      ),
    );

    try {
      final summary = await _supervisionApi.getPersonSummary(personRef);
      if (isClosed) return;

      if (!summary.linked) {
        emit(state.copyWith(isLoading: false, summary: () => summary));

        return;
      }

      final today = clock.now();
      final from = today.subtract(const Duration(days: 6));
      final results = await Future.wait([
        _supervisionApi.getPersonDayRange(
          personRef,
          from: NotebookItemCatalog.formatIsoDay(from),
          to: NotebookItemCatalog.formatIsoDay(today),
        ),
        _supervisionApi.getPersonMedals(personRef),
      ]);
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          summary: () => summary,
          last7Days: results[0] as List<DayRangeItem>,
          medals: () => results[1] as MedalCollection,
        ),
      );
    } on CorePersonNotSyncedException {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, personNotSynced: true));
    } on CoreFeatureDisabledException {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, featureDisabled: true));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.message,
        ),
      );
    }
  }

  Future<DayView?> loadDay(String personRef, String day) async {
    try {
      return await _supervisionApi.getPersonDay(personRef, day);
    } on CoreApiException {
      return null;
    }
  }

  Future<String?> sendEncouragement({
    required String cohortId,
    required String personRef,
    String? text,
  }) async {
    emit(state.copyWith(isSendingEncouragement: true));
    try {
      final result = await _supervisionApi.encourage(
        cohortId: cohortId,
        opId: _uuid.v4(),
        personRefs: [personRef],
        text: text,
      );
      if (isClosed) return null;

      final wasSent = result.sent.contains(personRef);
      emit(
        state.copyWith(
          isSendingEncouragement: false,
          encouragementSent: wasSent,
        ),
      );

      return wasSent ? null : 'تعذر إرسال التشجيع';
    } on CoreRateLimitedException {
      if (isClosed) return 'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)';
      emit(state.copyWith(isSendingEncouragement: false));

      return 'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)';
    } on CoreApiException catch (exception) {
      if (isClosed) return exception.message;
      emit(state.copyWith(isSendingEncouragement: false));

      return exception.message;
    }
  }
}
