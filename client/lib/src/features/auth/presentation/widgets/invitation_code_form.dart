import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class InvitationCodeForm extends ConsumerStatefulWidget {
  const InvitationCodeForm({super.key});

  @override
  ConsumerState<InvitationCodeForm> createState() => _InvitationCodeFormState();
}

class _InvitationCodeFormState extends ConsumerState<InvitationCodeForm> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      bloc: ref.read(authBlocProvider),
      builder: (_, state) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            TextFormField(
              key: InvitationCodeFormKeys.codeField,
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'كود الدعوة',
                helperText: 'يمكنك أن تسأل أحد المشرفين ليعطيك كود دعوة',
              ),
              maxLines: null,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _applyInvitationCode(),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'برجاء إدخال كود الدخول لتفعيل حسابك';
                }

                return null;
              },
            ),
            FilledButton(
              key: InvitationCodeFormKeys.applyButton,
              onPressed: state is AuthLoading ? null : _applyInvitationCode,
              child: const Text('تفعيل الحساب بالكود'),
            ),
          ],
        ),
      ),
    );
  }

  void _applyInvitationCode() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    ref
        .read(authBlocProvider)
        .add(ApplyInvitationCode(_codeController.text.trim()));
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
}

abstract final class InvitationCodeFormKeys extends WidgetKeys {
  static const Key codeField = ValueKey((InvitationCodeFormKeys, #codeField));
  static const Key applyButton = ValueKey((
    InvitationCodeFormKeys,
    #applyButton,
  ));
}
