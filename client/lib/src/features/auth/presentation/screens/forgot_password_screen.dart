import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/utils/snackbar_icons.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final _authBloc = ref.read(authBlocProvider);

  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('نسيت كلمة المرور'),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: BlocSelector<AuthBloc, AuthState, bool>(
            bloc: _authBloc,
            selector: (state) => state is AuthLoading,
            builder: (context, loading) {
              return SingleChildScrollView(
                child: Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: !_sent
                      ? [
                          Image.asset('assets/images/forgot-password.png'),
                          Text(
                            'سيتم إرسال لينك لتغيير كلمة المرور على بريدك الإلكتروني المسجل بالتطبيق',
                            style: theme.textTheme.titleLarge,
                          ),
                          TextFormField(
                            key: ForgotPasswordScreenKeys.emailFieldKey,
                            decoration: const InputDecoration(
                              labelText: 'البريد الإلكتروني',
                            ),
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _sendResetLink(),
                            autovalidateMode: AutovalidateMode.onUnfocus,
                            validator: (email) {
                              if (email == null || email.isEmpty) {
                                return 'البريد الإلكتروني لا يمكن أن يكون فارغاً';
                              } else if (!emailRegex.hasMatch(email)) {
                                return 'البريد الإلكتروني غير صالح';
                              }

                              return null;
                            },
                            controller: _emailController,
                          ),
                          FilledButton(
                            key:
                                ForgotPasswordScreenKeys.sendResetLinkButtonKey,
                            onPressed: loading ? null : _sendResetLink,
                            child: loading
                                ? const CircularProgressIndicator()
                                : const Text('إرسال'),
                          ),
                        ]
                      : [
                          Image.asset('assets/images/email-verification.png'),
                          Text(
                            'إذا كان ${_emailController.text} مسجلاً بالفعل في التطبيق، سيتم إرسال لينك لتغيير كلمة المرور على بريدك الإلكتروني',
                            style: theme.textTheme.titleLarge,
                          ),
                          FilledButton(
                            key: ForgotPasswordScreenKeys.backButtonKey,
                            onPressed: () => Navigator.pop(context),
                            child: const Text('رجوع'),
                          ),
                        ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _sendResetLink() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid || _authBloc.state is AuthLoading) return;

    _authBloc.add(
      SendPasswordResetEmail(
        email: _emailController.text,
      ),
    );

    final result = await _authBloc.stream.firstWhere(
      (state) => state is! AuthLoading,
    );

    if (result is AuthExceptionState && mounted) {
      ScaffoldMessenger.of(context).showErrorSnackBar(
        result.exception.toString(),
      );
    } else if (mounted) {
      // ignore: use-setstate-synchronously
      setState(() => _sent = true);
    }
  }
}

final class ForgotPasswordScreenKeys extends WidgetKeys {
  static const emailFieldKey = ValueKey((
    ForgotPasswordScreenKeys,
    #emailFieldKey,
  ));
  static const sendResetLinkButtonKey = ValueKey((
    ForgotPasswordScreenKeys,
    #sendResetLinkButtonKey,
  ));
  static const backButtonKey = ValueKey((
    ForgotPasswordScreenKeys,
    #backButtonKey,
  ));
}
