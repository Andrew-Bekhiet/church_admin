import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/snackbar_icons.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/invitation_code_form.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/sign_out_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EmailVerificationScreen extends ConsumerWidget {
  const EmailVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).auth;
    final authBloc = ref.read(authBlocProvider);
    final themeData = Theme.of(context);

    return BlocBuilder<AuthBloc, AuthState>(
      bloc: authBloc,
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        final email = switch (state.unwrapped) {
          AuthAuthenticated(:final authUser) => authUser.email,
          _ => texts.emailVerification.yourEmail,
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(texts.emailVerification.title),
            actions: const [SignOutButton()],
          ),
          body: Padding(
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Image.asset(
                    'assets/images/email-verification.png',
                  ),
                  Text(
                    texts.emailVerification.sent(email: email),
                    style: themeData.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    texts.emailVerification.checkSpam,
                    style: themeData.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    const SizedBox(height: 10),
                  FilledButton(
                    key: EmailVerificationScreenKeys.confirmEmailButtonKey,
                    onPressed: () => authBloc.add(const ReloadUser()),
                    child: Text(texts.emailVerification.confirm),
                  ),
                  FilledButton.tonal(
                    key: EmailVerificationScreenKeys.resendEmailButtonKey,
                    style: themeData.filledTonalButtonStyleWorkaround,
                    onPressed: isLoading
                        ? null
                        : () async {
                            final scaffoldMessenger = ScaffoldMessenger.of(
                              context,
                            );

                            authBloc.add(const SendEmailVerification());
                            final nextState = await authBloc.stream.firstWhere(
                              (state) => state is! AuthLoading,
                            );

                            if (nextState is AuthExceptionState) {
                              scaffoldMessenger.showErrorSnackBar(
                                nextState.exception.toString(),
                              );
                            } else {
                              scaffoldMessenger.showInfoSnackBar(
                                texts.emailVerification.resent,
                              );
                            }
                          },
                    child: Text(texts.emailVerification.resend),
                  ),
                  Text(
                    texts.emailVerification.haveInvitation,
                    style: themeData.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const InvitationCodeForm(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final class EmailVerificationScreenKeys extends WidgetKeys {
  static const confirmEmailButtonKey = ValueKey((
    EmailVerificationScreenKeys,
    #confirmEmailButtonKey,
  ));
  static const resendEmailButtonKey = ValueKey((
    EmailVerificationScreenKeys,
    #resendEmailButtonKey,
  ));
}
