import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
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
