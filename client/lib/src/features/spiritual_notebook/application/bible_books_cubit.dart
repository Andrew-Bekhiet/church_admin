import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BibleBooksCubit extends Cubit<BibleBooksState> {
  final CoreGroupRulesApi _api;

  BibleBooksCubit({CoreGroupRulesApi? api})
    : _api = api ?? globalProviderContainer.read(coreGroupRulesApiProvider),
      super(const BibleBooksNotAsked());

  Future<void> load() async {
    if (!state.needsLoading) return;
    emit(const BibleBooksLoading());
    BibleBooksState read;
    try {
      read = BibleBooksLoaded(await _api.getBibleBooks());
    } on CoreApiException catch (error) {
      read = BibleBooksFailed(error);
    }
    if (!isClosed) emit(read);
  }
}
