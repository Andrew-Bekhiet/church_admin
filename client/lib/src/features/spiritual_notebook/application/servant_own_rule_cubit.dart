import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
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
