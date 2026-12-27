import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/password_form_field.dart';
import 'package:church_admin/src/features/local_auth/application/biometrics_auth_cubit.dart';
import 'package:church_admin/src/features/local_auth/application/biometrics_auth_state.dart';
import 'package:church_admin/src/features/local_auth/presentation/widgets/sign_out_confirmation_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class BiometricsAuthScreen extends ConsumerStatefulWidget {
  final AppRoute? next;

  const BiometricsAuthScreen({this.next, super.key});

  @override
  ConsumerState<BiometricsAuthScreen> createState() =>
      _BiometricsAuthScreenState();
}

class _BiometricsAuthScreenState extends ConsumerState<BiometricsAuthScreen> {
  final _passwordText = TextEditingController();
  final _form = GlobalKey<FormState>();
  late final BiometricsAuthCubit _cubit = BiometricsAuthCubit(
    next: widget.next,
    localAuthService: ref.read(localAuthServiceProvider),
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
    authRepository: ref.read(authRepositoryProvider),
    authStorage: ref.read(authStorageProvider),
    encryptionService: ref.read(encryptionServiceProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(
      _cubit.initialize().then((_) async {
        if (!_cubit.state.canCheckBiometrics) return;

        await _cubit.authenticateBiometrically(isAutoPrompted: true);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).localAuth;
    final size = MediaQuery.sizeOf(context);
    final themeData = Theme.of(context);

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<BiometricsAuthCubit, BiometricsAuthState>(
        listenWhen: (previous, current) =>
            previous is! BiometricsAuthWrongPassword &&
            current is BiometricsAuthWrongPassword,
        listener: (context, _) {
          _passwordText.clear();
          showDialog<void>(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(
                texts.lockScreen.wrongPasswordTitle,
                key: BiometricsAuthScreenKeys.wrongPasswordTitle,
              ),
            ),
          );
        },
        builder: (_, state) => Scaffold(
          appBar: AppBar(
            toolbarHeight: size.width,
            leading: widget.next != null ? const BackButton() : null,
            actions: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: TextButton.icon(
                  key: BiometricsAuthScreenKeys.signOutButtonKey,
                  onPressed: _confirmSignOut,
                  icon: const Icon(Symbols.logout),
                  label: Text(texts.lockScreen.signOut),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: SafeArea(
                child: Image.asset(state.imageAsset, fit: BoxFit.scaleDown),
              ),
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: <Widget>[
                  PasswordFormField(
                    key: BiometricsAuthScreenKeys.passwordFieldKey,
                    onFieldSubmitted: _submit,
                    onChanged: (_) => _cubit.clearError(),
                    controller: _passwordText,
                    decoration: InputDecoration(
                      labelText: texts.lockScreen.passwordLabel,
                      errorText: switch (state) {
                        BiometricsAuthFailure() =>
                          texts.lockScreen.verificationFailed,
                        _ => null,
                      },
                    ),
                    validator: (password) =>
                        password == null || password.isEmpty
                        ? texts.lockScreen.passwordRequired
                        : null,
                    textInputAction: TextInputAction.done,
                  ),
                  FilledButton(
                    key: BiometricsAuthScreenKeys.submitButtonKey,
                    onPressed: () => _submit(_passwordText.text),
                    child: Text(texts.lockScreen.submit),
                  ),
                  if (state.canCheckBiometrics)
                    FilledButton.tonalIcon(
                      key: BiometricsAuthScreenKeys.biometricsButtonKey,
                      style: themeData.filledTonalButtonStyleWorkaround,
                      icon: const Icon(Symbols.fingerprint),
                      label: Text(
                        texts.lockScreen.retryWithBiometrics,
                        textAlign: TextAlign.center,
                      ),
                      onPressed: state is BiometricsAuthAuthenticating
                          ? null
                          : () => unawaited(_cubit.authenticateBiometrically()),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(String password) {
    if (!(_form.currentState?.validate() ?? false)) return;

    unawaited(_cubit.submitPassword(password));
  }

  Future<void> _confirmSignOut() async {
    final authBloc = ref.read(authBlocProvider);

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (_) => const SignOutConfirmationDialog(),
        ) ??
        false;

    if (!confirmed || !mounted) return;

    authBloc.add(const SignOut(SignOutSource.biometricsLockScreen));
  }

  @override
  void dispose() {
    _passwordText.dispose();
    unawaited(_cubit.close());
    super.dispose();
  }
}

abstract final class BiometricsAuthScreenKeys extends WidgetKeys {
  static const Key passwordFieldKey = ValueKey((
    BiometricsAuthScreenKeys,
    #passwordFieldKey,
  ));
  static const Key biometricsButtonKey = ValueKey((
    BiometricsAuthScreenKeys,
    #biometricsButtonKey,
  ));
  static const Key submitButtonKey = ValueKey((
    BiometricsAuthScreenKeys,
    #submitButtonKey,
  ));
  static const Key signOutButtonKey = ValueKey((
    BiometricsAuthScreenKeys,
    #signOutButtonKey,
  ));
  static const Key wrongPasswordTitle = ValueKey((
    BiometricsAuthScreenKeys,
    #wrongPasswordTitle,
  ));
}
