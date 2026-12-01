import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServantLeaderboardCubit extends Cubit<ServantLeaderboardState> {
  final CoreSupervisionApi _supervisionApi;
  int _requestSeq = 0;

  ServantLeaderboardCubit({required this._supervisionApi})
    : super(const ServantLeaderboardState());

  Future<void> load({String? period, int? studyYear}) async {
    final requestId = ++_requestSeq;
    final targetPeriod = period ?? state.period;
    final targetYear = studyYear ?? state.selectedStudyYear;

    emit(
      state.copyWith(
        isLoading: true,
        featureDisabled: false,
        period: targetPeriod,
        selectedStudyYear: () => targetYear,
        errorMessage: () => null,
      ),
    );

    try {
      final data = await _supervisionApi.getLeaderboard(
        period: targetPeriod,
        studyYear: targetYear,
      );
      if (isClosed || requestId != _requestSeq) return;

      emit(
        state.copyWith(
          isLoading: false,
          selectedStudyYear: () => data.studyYear,
          data: () => data,
        ),
      );
    } on CoreFeatureDisabledException {
      if (isClosed || requestId != _requestSeq) return;
      emit(state.copyWith(isLoading: false, featureDisabled: true));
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
}
