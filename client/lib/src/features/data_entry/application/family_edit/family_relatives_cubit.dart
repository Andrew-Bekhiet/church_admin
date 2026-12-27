import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/features/data_entry/application/family_edit/family_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/family_edit/family_relatives_load_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyRelativesCubit extends Cubit<FamilyRelativesLoadState> {
  final FamilyFormController _form;
  final FamiliesDAO _familiesDAO;
  final LoggingService _logging;

  FamilyRelativesCubit({
    required this._form,
    required this._familiesDAO,
    required this._logging,
  }) : super(
         _form.isCreate
             ? const FamilyRelativesLoaded()
             : const FamilyRelativesLoading(),
       );

  Future<void> loadSavedRelatives() async {
    final saved = _form.savedObject;
    if (saved == null) return;

    try {
      final loaded = await _familiesDAO.getFamilyRelatedFamilies(
        familyId: saved.id,
      );
      if (isClosed || _form.isDisposed) return;

      if (loaded != null) _form.useLoadedRelatives(loaded);
      emit(const FamilyRelativesLoaded());
    } on Exception catch (error, stackTrace) {
      unawaited(
        _logging.exception(
          LogRecord(
            moduleName: '$FamilyRelativesCubit',
            eventName: 'loadSavedRelatives',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );
      if (isClosed) return;

      emit(const FamilyRelativesFailedToLoad());
    }
  }
}
