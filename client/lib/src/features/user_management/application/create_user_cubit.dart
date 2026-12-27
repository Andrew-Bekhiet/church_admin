import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/analytics/domain/models/attempt_outcome.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/domain/create_user_request.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:flutter/foundation.dart';

class CreateUserCubit extends UserFormCubit {
  final FunctionsService _functions;

  CreateUserCubit({
    required UserDraft initial,
    FunctionsService? functions,
    super.analyticsService,
    super.loggingService,
  }) : _functions = functions ?? FunctionsService.I,
       super(initial);

  @override
  @protected
  Future<String> persist(UserDraft draft) =>
      _functions.createUser(CreateUserRequest.fromDraft(draft));

  @override
  @protected
  UserSaveAttemptEvent saveEventOf(UserDraft draft, AttemptOutcome outcome) =>
      UserCreate(draft, outcome);
}
