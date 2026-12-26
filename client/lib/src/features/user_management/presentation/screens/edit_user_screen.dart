import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_user_form.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class EditUserScreen extends StatefulWidget {
  final UserEditIntent intent;

  const EditUserScreen({required this.intent, super.key});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

abstract final class EditUserScreenKeys extends WidgetKeys {
  static const Key saveButton = ValueKey((EditUserScreenKeys, #saveButton));
  static const Key errorMessage = ValueKey((EditUserScreenKeys, #errorMessage));
}

class _EditUserScreenState extends State<EditUserScreen> {
  static const String _mixedServiceScopesMessage =
      'لا يمكن الجمع بين أمانة على جميع السنوات الدراسية وأمانة على سنة محددة '
      'في نفس الخدمة. احذف إحداهما';

  late final UserFormCubit _cubit = switch (widget.intent) {
    CreateUser() => CreateUserCubit(
      initial: UserDraft.forNewUser(DateTime.now()),
    ),
    UpdateUser(:final user) => EditUserCubit(user: user),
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
          builder: (context, state) => SingleChildScrollView(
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

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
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

  String _messageFor(Object error) => switch (error) {
    UserFormValidationError() => 'برجاء إكمال البيانات المطلوبة',
    MixedServiceScopesException(:final services) =>
      '$_mixedServiceScopesMessage من: '
          '${services.map((service) => service.name).join('، ')}',
    FirebaseFunctionsException(message: 'user/mixed-service-scopes') =>
      _mixedServiceScopesMessage,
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
}
