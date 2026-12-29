import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_medals_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServantOwnMedalsCubit extends Cubit<ServantOwnMedalsState> {
  final CoreNotebookApi _notebookApi;

  ServantOwnMedalsCubit({CoreNotebookApi? notebookApi})
    : _notebookApi =
          notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
      super(const ServantOwnMedalsLoading());

  Future<void> load(String profileId) async {
    if (state is ServantOwnMedalsLoadFailed) {
      emit(const ServantOwnMedalsLoading());
    }
    try {
      final medals = await _notebookApi.getMedals(profileId);
      if (isClosed) return;
      emit(ServantOwnMedalsLoaded(medals));
    } on CoreApiException catch (error) {
      if (isClosed) return;
      emit(ServantOwnMedalsLoadFailed(error));
    }
  }
}
