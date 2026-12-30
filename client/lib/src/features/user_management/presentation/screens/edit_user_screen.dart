import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/save_refusal.dart';
import 'package:church_admin/src/features/user_management/application/create_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/edit_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_state.dart';
import 'package:church_admin/src/features/user_management/domain/mixed_service_scopes_exception.dart';
import 'package:church_admin/src/features/user_management/domain/person_already_linked_exception.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/domain/user_form_validation_error.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_user_form.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditUserScreen extends ConsumerStatefulWidget {
  final UserEditIntent intent;

  const EditUserScreen({required this.intent, super.key});

  @override
  ConsumerState<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends ConsumerState<EditUserScreen> {
  late final UserFormCubit _cubit = switch (widget.intent) {
    CreateUser() => CreateUserCubit(
      initial: UserDraft.forNewUser(DateTime.now()),
      functions: ref.read(functionsServiceProvider),
      analyticsService: AnalyticsService.I,
      loggingService: LoggingService.I,
    ),
    UpdateUser(:final user) => EditUserCubit(
      user: user,
      usersDao: ref.read(databaseServiceProvider).users,
      permissionsDao: ref.read(databaseServiceProvider).userPermissions,
      invitationsDao: ref.read(databaseServiceProvider).invitations,
      authBloc: ref.read(authBlocProvider),
      analyticsService: AnalyticsService.I,
      loggingService: LoggingService.I,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (widget.intent) {
            CreateUser() => texts.editUser.createTitle,
            UpdateUser() => texts.editUser.updateTitle,
          }),
        ),
        body: BlocConsumer<UserFormCubit, UserFormState>(
          listener: _listenToFormState,
          builder: (_, state) => SingleChildScrollView(
            child: BlocBuilder<AuthBloc, AuthState>(
              bloc: ref.read(authBlocProvider),
              builder: (_, authState) => EditUserForm(
                intent: widget.intent,
                draft: state.draft,
                caller: switch (authState.unwrapped) {
                  AuthAuthenticated(:final userData) => userData,
                  _ => null,
                },
              ),
            ),
          ),
        ),
        floatingActionButton: BlocBuilder<UserFormCubit, UserFormState>(
          builder: (context, state) => FloatingActionButton.extended(
            key: EditUserScreenKeys.saveButton,
            label: Text(texts.editUserForm.save),
            icon: state is UserFormSaving
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorScheme.of(context).onPrimaryContainer,
                    ),
                  )
                : const Icon(Icons.save),
            onPressed: state is UserFormSaving ? null : _cubit.save,
          ),
        ),
      ),
    );
  }

  void _listenToFormState(BuildContext context, UserFormState state) {
    switch (state) {
      case UserFormSaved(:final uid):
        if (widget.intent case CreateUser()) {
          unawaited(ViewUserRoute(uid: uid).pushReplacement(context));
        } else {
          Navigator.of(context).pop();
        }

      case UserFormEditing(error: final error?):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                _messageFor(error),
                key: EditUserScreenKeys.errorMessage,
              ),
            ),
          );

      case UserFormEditing() || UserFormSaving():
        return;
    }
  }

  String _messageFor(Object error) {
    if (SaveRefusal.maybeOf(error) case final refusal?) {
      return Translations.of(
        context,
      ).core.error.changeRefused(code: refusal.code);
    }

    final texts = Translations.of(context).userManagement;

    return switch (error) {
      UserFormValidationError() => texts.editUser.failure.validation,
      MixedServiceScopesException(:final services) =>
        texts.editUser.failure.mixedServiceScopes(
          services: services
              .map((service) => service.name)
              .join(
                texts.editUser.failure.servicesSeparator,
              ),
        ),
      PersonAlreadyLinkedException() =>
        texts.editUser.failure.personAlreadyLinked,
      FirebaseFunctionsException(message: 'user/person-already-linked') =>
        texts.editUser.failure.personAlreadyLinked,
      FirebaseFunctionsException(message: 'user/email-taken') =>
        texts.editUser.failure.emailTaken,
      FirebaseFunctionsException(message: 'user/name-taken') =>
        texts.editUser.failure.nameTaken,
      FirebaseFunctionsException(message: 'invitation/scope-required') =>
        texts.editUser.failure.scopeRequired,
      FirebaseFunctionsException(message: 'invitation/scope-not-manageable') =>
        texts.editUser.failure.scopeNotManageable,
      _ => error.toString(),
    };
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class EditUserScreenKeys extends WidgetKeys {
  static const Key saveButton = ValueKey((EditUserScreenKeys, #saveButton));
  static const Key errorMessage = ValueKey((EditUserScreenKeys, #errorMessage));
}
