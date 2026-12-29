import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AnswerFollowersCubit extends Cubit<AnswerFollowersState> {
  final String _profileId;
  final CoreNotebookApi _notebookApi;

  AnswerFollowersCubit({
    required this._profileId,
    CoreNotebookApi? notebookApi,
  }) : _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       super(const AnswerFollowersLoading());

  Future<void> load() async {
    emit(const AnswerFollowersLoading());
    AnswerFollowersState read;
    try {
      read = AnswerFollowersLoaded(
        await _notebookApi.getFollowers(_profileId),
      );
    } on CoreApiException catch (error) {
      read = AnswerFollowersFailed(error);
    }
    if (!isClosed) emit(read);
  }
}
