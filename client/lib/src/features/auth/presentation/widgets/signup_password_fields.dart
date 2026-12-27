import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/new_password_field.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/password_form_field.dart';
import 'package:material_ui/material_ui.dart';

class SignupPasswordFields extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmationController;
  final Future<void> Function() onSubmit;

  const SignupPasswordFields({
    required this.emailController,
    required this.passwordController,
    required this.passwordConfirmationController,
    required this.onSubmit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).auth;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: NewPasswordField(
            key: LoginScreenKeys.passwordFieldKey,
            controller: passwordController,
            getEmail: () => emailController.text.trim(),
          ),
        ),
        PasswordFormField(
          key: LoginScreenKeys.passwordConfirmationFieldKey,
          labelText: texts.login.confirmPassword,
          autoFillHints: const [AutofillHints.newPassword],
          controller: passwordConfirmationController,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => onSubmit(),
          validator: (password) {
            if (password != passwordController.text) {
              return texts.login.passwordsDiffer;
            }

            return null;
          },
        ),
      ],
    );
  }
}
