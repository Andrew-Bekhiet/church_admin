import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServantOwnRuleCubit extends Cubit<ServantOwnRuleState> {
  final CoreNotebookApi _notebookApi;
  int _loadSeq = 0;

  ServantOwnRuleCubit({CoreNotebookApi? notebookApi})
    : _notebookApi =
          notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
      super(const ServantOwnRuleLoading());

  /// Loads the rule; a reload keeps the shown rule until the new one comes,
  /// and keeps it when the reload fails.
  Future<void> load(String profileId) async {
    final loadId = ++_loadSeq;
    if (state is ServantOwnRuleLoadFailed) emit(const ServantOwnRuleLoading());
    try {
      final rule = await _notebookApi.getRule(profileId);
      if (isClosed || loadId != _loadSeq) return;
      emit(ServantOwnRuleLoaded(rule));
    } on CoreApiException catch (error) {
      if (isClosed || loadId != _loadSeq || state is ServantOwnRuleLoaded) {
        return;
      }
      emit(ServantOwnRuleLoadFailed(error));
    }
  }
}
