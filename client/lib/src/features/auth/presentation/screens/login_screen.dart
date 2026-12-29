import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/utils/snackbar_icons.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_exception.dart';
import 'package:church_admin/src/features/auth/domain/models/legal_document.dart';
import 'package:church_admin/src/features/auth/domain/models/login_screen_mode.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/auth_form.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/auth_mode_switch.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/login_title.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

final emailRegex = RegExp(
  r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
);

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final authBloc = ref.read(authBlocProvider);

  bool _isLogin = true;

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmationController = TextEditingController();

  late final _termsOfServiceRecognizer = TapGestureRecognizer()
    ..onTap = () => _openLegalDocument(LegalDocument.termsOfService);

  late final _privacyPolicyRecognizer = TapGestureRecognizer()
    ..onTap = () => _openLegalDocument(LegalDocument.privacyPolicy);

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);

    return BlocConsumer<AuthBloc, AuthState>(
      bloc: authBloc,
      listener: (context, state) {
        if (state is! AuthExceptionState) return;

        final exception = state.exception;
        if (exception is EmailAlreadyInUseException) {
          ScaffoldMessenger.of(context).showInfoSnackBar(
            'الحساب مسجل بالفعل. قم بتسجيل الدخول',
          );
          setState(() => _isLogin = true);

          return;
        }

        ScaffoldMessenger.of(context).showErrorSnackBar(
          switch (exception) {
            IncorrectCredentialsException() =>
              'كلمة سر أو بريد إلكتروني غير صحيح',
            WeakPasswordException() =>
              'كلمة السر ضعيفة. برجاء اختيار كلمة سر أقوى',
            TooManyAttemptsException() =>
              'محاولات كثيرة. برجاء المحاولة مرة أخرى بعد قليل',
            AuthNetworkException() =>
              'تعذر الاتصال بالخادم. تأكد من اتصالك بالإنترنت',
            _ when _isLogin => 'تعذر تسجيل الدخول. برجاء المحاولة مرة أخرى.',
            UnknownAuthException() =>
              'تعذر إنشاء الحساب. برجاء المحاولة مرة أخرى.',
            _ => 'حدث خطأ غير متوقع. برجاء المحاولة مرة أخرى.',
          },
        );
      },
      builder: (_, state) {
        final loading = state is AuthLoading;

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const SessionReplayUnmask(child: LoginTitle()),
                  SessionReplayUnmask(
                    child: SizedBox(
                      height: screenSize.shortestSide,
                      width: screenSize.shortestSide,
                      child: Image.asset(
                        'assets/images/login-signup.png',
                        fit: BoxFit.scaleDown,
                      ),
                    ),
                  ),
                  AuthForm(
                    isLogin: _isLogin,
                    loading: loading,
                    formKey: _formKey,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    passwordConfirmationController:
                        _passwordConfirmationController,
                    termsOfServiceRecognizer: _termsOfServiceRecognizer,
                    privacyPolicyRecognizer: _privacyPolicyRecognizer,
                    onSubmit: _submit,
                  ),
                  SessionReplayUnmask(
                    child: AuthModeSwitch(
                      isLogin: _isLogin,
                      onToggle: _toggleMode,
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openLegalDocument(LegalDocument document) {
    AnalyticsService.I.track(LegalDocumentOpen(document));

    return ref.read(launcherServiceProvider).launchUrl(Uri.parse(document.url));
  }

  void _toggleMode() {
    setState(() => _isLogin = !_isLogin);
    AnalyticsService.I.track(
      LoginModeSwitch(
        _isLogin ? LoginScreenMode.login : LoginScreenMode.signUp,
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      authBloc.add(
        _isLogin
            ? SignInWithEmailPassword(
                email: _emailController.text.toLowerCase().trim(),
                password: _passwordController.text,
              )
            : SignUpWithEmailPassword(
                email: _emailController.text.toLowerCase().trim(),
                password: _passwordController.text,
              ),
      );
    } on Exception catch (e, stackTrace) {
      if (mounted) {
        await LoggingService.I.showErrorDialogAndReport(
          context,
          LogRecord(
            error: e,
            stackTrace: stackTrace,
            data: {'email': _emailController.text},
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();

    _termsOfServiceRecognizer.dispose();
    _privacyPolicyRecognizer.dispose();

    super.dispose();
  }
}

abstract final class LoginScreenKeys extends WidgetKeys {
  static const Key emailFieldKey = ValueKey((LoginScreenKeys, #emailFieldKey));
  static const Key passwordFieldKey = ValueKey((
    LoginScreenKeys,
    #passwordFieldKey,
  ));
  static const Key passwordConfirmationFieldKey = ValueKey((
    LoginScreenKeys,
    #passwordConfirmationFieldKey,
  ));
  static const Key forgotPasswordButtonKey = ValueKey((
    LoginScreenKeys,
    #forgotPasswordButtonKey,
  ));
  static const Key loginSignupButtonKey = ValueKey((
    LoginScreenKeys,
    #loginSignupButtonKey,
  ));
  static const Key switchLoginSignupButtonKey = ValueKey((
    LoginScreenKeys,
    #switchLoginSignupButtonKey,
  ));
}
