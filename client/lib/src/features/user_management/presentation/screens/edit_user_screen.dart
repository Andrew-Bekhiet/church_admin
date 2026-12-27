import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/user_management/application/create_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/edit_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_state.dart';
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
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (widget.intent) {
            CreateUser() => 'إضافة خادم',
            UpdateUser() => 'تعديل بيانات الخادم',
          }),
        ),
        body: BlocConsumer<UserFormCubit, UserFormState>(
          listener: _listenToFormState,
          builder: (_, state) => SingleChildScrollView(
            child: EditUserForm(intent: widget.intent, draft: state.draft),
          ),
        ),
        floatingActionButton: BlocBuilder<UserFormCubit, UserFormState>(
          builder: (context, state) => FloatingActionButton.extended(
            key: EditUserScreenKeys.saveButton,
            label: const Text('حفظ'),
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
          ..showSnackBar(SnackBar(content: Text(_messageFor(error))));

      case UserFormEditing() || UserFormSaving():
        return;
    }
  }

  String _messageFor(Object error) => switch (error) {
    UserFormValidationError() => 'برجاء إكمال البيانات المطلوبة',
    PersonAlreadyLinkedException() => 'هذا المخدوم مرتبط بحساب آخر بالفعل',
    FirebaseFunctionsException(message: 'user/person-already-linked') =>
      'هذا المخدوم مرتبط بحساب آخر بالفعل',
    FirebaseFunctionsException(message: 'user/email-taken') =>
      'البريد الإلكتروني مستخدم بحساب آخر',
    FirebaseFunctionsException(message: 'user/name-taken') =>
      'الاسم مستخدم بحساب آخر',
    FirebaseFunctionsException(message: 'invitation/scope-required') =>
      'يجب تعيين المستخدم الجديد أميناً على منطقة أو خدمة أو مجموعة',
    FirebaseFunctionsException(message: 'invitation/scope-not-manageable') =>
      'لا يمكنك إضافة مستخدم خارج نطاق صلاحياتك',
    _ => error.toString(),
  };

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class EditUserScreenKeys extends WidgetKeys {
  static const Key saveButton = ValueKey((EditUserScreenKeys, #saveButton));
}
