import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServantClassCubit extends Cubit<ServantClassState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  int _requestSeq = 0;

  ServantClassCubit({
    required this._supervisionApi,
    required this._personResolver,
  }) : super(const ServantClassState());

  Future<void> loadCohort(String cohortId) async {
    final requestId = ++_requestSeq;
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final summary = await _supervisionApi.getCohortSummary(cohortId);
      if (isClosed || requestId != _requestSeq) return;

      final resolved = await _personResolver.resolveAll(
        summary.items.map((item) => item.personRef),
      );
      if (isClosed || requestId != _requestSeq) return;

      emit(
        state.copyWith(
          isLoading: false,
          summary: () => summary,
          directory: resolved,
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

  void setFilter(ServantClassFilter filter) {
    if (state.filter == filter) return;
    emit(state.copyWith(filter: filter));
  }
}
