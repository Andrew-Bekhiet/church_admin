import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/login_password_fields.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/signup_agreement_text.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/signup_password_fields.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class AuthForm extends StatelessWidget {
  final bool isLogin;
  final bool loading;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmationController;
  final TapGestureRecognizer termsOfServiceRecognizer;
  final TapGestureRecognizer privacyPolicyRecognizer;
  final Future<void> Function() onSubmit;

  const AuthForm({
    required this.isLogin,
    required this.loading,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.passwordConfirmationController,
    required this.termsOfServiceRecognizer,
    required this.privacyPolicyRecognizer,
    required this.onSubmit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).auth;
    final theme = Theme.of(context);

    return Column(
      children: [
        Center(
          child: Text(
            texts.login.prompt,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
          ),
        ),
        const SizedBox(height: 10),
        AutofillGroup(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: TextFormField(
                    key: LoginScreenKeys.emailFieldKey,
                    decoration: InputDecoration(
                      labelText: texts.login.email,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUnfocus,
                    validator: (email) {
                      if (email == null || email.isEmpty) {
                        return texts.login.emailEmpty;
                      } else if (!emailRegex.hasMatch(email.trim())) {
                        return texts.login.emailInvalid;
                      }

                      return null;
                    },
                    controller: emailController,
                  ),
                ),
                if (isLogin)
                  LoginPasswordFields(
                    passwordController: passwordController,
                    onSubmit: onSubmit,
                  )
                else
                  SignupPasswordFields(
                    emailController: emailController,
                    passwordController: passwordController,
                    passwordConfirmationController:
                        passwordConfirmationController,
                    onSubmit: onSubmit,
                  ),
                FilledButton(
                  key: LoginScreenKeys.loginSignupButtonKey,
                  onPressed: loading ? null : onSubmit,
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : Text(isLogin ? texts.login.signIn : texts.login.signUp),
                ),
                if (!isLogin) ...[
                  const SizedBox(height: 10),
                  SignupAgreementText(
                    termsOfServiceRecognizer: termsOfServiceRecognizer,
                    privacyPolicyRecognizer: privacyPolicyRecognizer,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
