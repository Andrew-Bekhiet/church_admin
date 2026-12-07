import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServantOwnRuleCubit extends Cubit<ServantRuleState> {
  final CoreNotebookApi _notebookApi;
  int _loadSeq = 0;

  ServantOwnRuleCubit({CoreNotebookApi? notebookApi})
    : _notebookApi =
          notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
      super(const ServantRuleState(canEdit: false));

  Future<void> load(String profileId) async {
    final requestId = ++_loadSeq;
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final rule = await _notebookApi.getRule(profileId);
      if (isClosed || requestId != _loadSeq) return;
      emit(state.copyWith(isLoading: false, rule: () => rule));
    } on CoreApiException catch (exception) {
      if (isClosed || requestId != _loadSeq) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }
}
