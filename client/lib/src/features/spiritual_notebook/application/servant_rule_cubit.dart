import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantRuleCubit extends Cubit<ServantRuleState> {
  final CoreSupervisionApi _supervisionApi;
  final Uuid _uuid;

  ServantRuleCubit({
    required this._supervisionApi,
    this._uuid = const Uuid(),
  }) : super(const ServantRuleState());

  Future<void> loadRule(String personRef) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final rule = await _supervisionApi.getPersonRule(personRef);
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, rule: () => rule));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<String?> saveRule({
    required String personRef,
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
  }) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true, errorMessage: () => null));
    try {
      final updated = await _supervisionApi.setPersonRule(
        personRef: personRef,
        opId: _uuid.v4(),
        effectiveDate: effectiveDate,
        weekdays: weekdays,
      );
      if (isClosed) return null;
      emit(state.copyWith(isSaving: false, rule: () => updated));

      return null;
    } on CoreForbiddenException {
      if (isClosed) return 'ليست لديك صلاحية تعديل القانون';
      emit(state.copyWith(isSaving: false, canEdit: false));

      return 'ليست لديك صلاحية تعديل القانون';
    } on CoreApiException catch (exception) {
      if (isClosed) return exception.userMessage;
      emit(state.copyWith(isSaving: false));

      return exception.userMessage;
    }
  }

  Future<String?> updateLevel({
    required String personRef,
    required int level,
    required int part,
  }) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true));
    try {
      await _supervisionApi.setPersonLevel(
        personRef: personRef,
        opId: _uuid.v4(),
        level: level,
        part: part,
      );
      if (isClosed) return null;
      emit(state.copyWith(isSaving: false));

      return null;
    } on CoreForbiddenException {
      if (isClosed) return 'ليست لديك صلاحية تعديل المستوى';
      emit(state.copyWith(isSaving: false, canEdit: false));

      return 'ليست لديك صلاحية تعديل المستوى';
    } on CoreApiException catch (exception) {
      if (isClosed) return exception.userMessage;
      emit(state.copyWith(isSaving: false));

      return exception.userMessage;
    }
  }
}
