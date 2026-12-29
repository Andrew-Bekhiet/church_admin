import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/analytics/domain/models/attempt_outcome.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/user_management/application/user_form_state.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/domain/invitation_choice.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:church_admin/src/features/user_management/domain/user_form_validation_error.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class UserFormCubit extends Cubit<UserFormState> {
  final AnalyticsService _analyticsService;
  final LoggingService _loggingService;

  UserFormCubit(
    UserDraft initial, {
    AnalyticsService? analyticsService,
    LoggingService? loggingService,
  }) : _analyticsService = analyticsService ?? AnalyticsService.I,
       _loggingService = loggingService ?? LoggingService.I,
       super(UserFormEditing(initial));

  void setName(String name) => _emitEditing(
    state.draft.copyWith(
      name: name,
      person: switch (state.draft.person) {
        CreateNewPerson(:final gender) => CreateNewPerson(
          name: name,
          gender: gender,
        ),
        final other => other,
      },
    ),
  );

  void setEmail(String email) => _emitEditing(
    state.draft.copyWith(email: email.trim().toLowerCase()),
  );

  void selectPerson(PersonLink person) => _emitEditing(
    state.draft.copyWith(
      person: person,
      name: switch (person) {
        LinkExistingPerson(:final person) => person.name,
        CreateNewPerson(:final name) => name,
        NoPersonSelected() => state.draft.name,
      },
    ),
  );

  void togglePermission(UserPermission permission) {
    final permissions = state.draft.permissions;

    _emitEditing(
      state.draft.copyWith(
        permissions: PermissionsSet.fromSet(
          !permissions.contains(permission)
              ? {...permissions, permission}
              : {...permissions.where((p) => p != permission)},
        ),
      ),
    );
  }

  void setAdminOn(List<AdminOnData> adminOn) =>
      _emitEditing(state.draft.copyWith(adminOn: adminOn));

  void setInvitation(InvitationChoice invitation) => _emitEditing(
    state.draft.copyWith(invitation: invitation),
  );

  Future<void> save() async {
    if (state is! UserFormEditing) return;

    final draft = state.draft;
    if (!draft.isValid) {
      const validationError = UserFormValidationError();
      _analyticsService.track(
        saveEventOf(
          draft,
          UserManagementAnalyticsEvent.failedOutcomeOf(validationError),
        ),
      );
      emit(UserFormEditing(draft, error: validationError));

      return;
    }

    emit(UserFormSaving(draft));

    try {
      final uid = await persist(draft);

      _analyticsService.track(saveEventOf(draft, const AttemptSucceeded()));
      if (isClosed) return;

      emit(UserFormSaved(draft, uid));
    } catch (e, stackTrace) {
      unawaited(
        _loggingService.exception(
          LogRecord(
            moduleName: '$runtimeType',
            eventName: 'save',
            error: e,
            stackTrace: stackTrace,
          ),
        ),
      );
      _analyticsService.track(
        saveEventOf(draft, UserManagementAnalyticsEvent.failedOutcomeOf(e)),
      );
      if (isClosed) return;

      emit(UserFormEditing(draft, error: e));
    }
  }

  void _emitEditing(UserDraft draft) {
    if (state is! UserFormEditing) return;

    emit(UserFormEditing(draft));
  }

  @protected
  Future<String> persist(UserDraft draft);

  @protected
  UserSaveAttemptEvent saveEventOf(UserDraft draft, AttemptOutcome outcome);
}
