import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VerseCountsCubit extends Cubit<VerseCountsState> {
  final CoreGroupRulesApi _api;

  VerseCountsCubit({CoreGroupRulesApi? api})
    : _api = api ?? globalProviderContainer.read(coreGroupRulesApiProvider),
      super(const VerseCountsNotAsked());

  Future<void> load() async {
    if (state is VerseCountsLoading || state is VerseCountsLoaded) return;
    emit(const VerseCountsLoading());
    VerseCountsState read;
    try {
      read = VerseCountsLoaded(await _api.getVerseCounts());
    } on CoreApiException catch (error) {
      read = VerseCountsFailed(error);
    }
    if (!isClosed) emit(read);
  }
}
