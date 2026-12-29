import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_items_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OwnItemsCubit extends Cubit<OwnItemsState> {
  final CoreNotebookApi _notebookApi;
  final String _profileId;

  int _loadSeq = 0;

  OwnItemsCubit({required this._profileId, CoreNotebookApi? notebookApi})
    : _notebookApi =
          notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
      super(const OwnItemsLoading());

  /// A reload keeps what is shown until the new items come, and keeps it when
  /// the reload fails.
  Future<void> load() async {
    final loadId = ++_loadSeq;
    if (state is OwnItemsLoadFailed) emit(const OwnItemsLoading());
    OwnItemsState read;
    try {
      final own = await _notebookApi.getOwnItems(_profileId);
      read = own.isAvailable ? OwnItemsLoaded(own) : const OwnItemsHidden();
    } on CoreFeatureDisabledException {
      read = const OwnItemsHidden();
    } on CoreApiException catch (error) {
      if (state is OwnItemsLoaded) return;
      read = OwnItemsLoadFailed(error);
    }
    if (!isClosed && loadId == _loadSeq) emit(read);
  }

  /// Shows what an editor saved, without waiting for it to be read.
  void show(OwnItems own) {
    if (isClosed) return;
    _loadSeq++;
    emit(OwnItemsLoaded(own));
  }
}
