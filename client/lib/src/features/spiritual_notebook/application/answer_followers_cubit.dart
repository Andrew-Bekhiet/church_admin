import 'package:church_admin/church_admin.dart';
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
