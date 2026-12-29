import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/utils/snackbar_icons.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/user_management/application/password_reset_cubit.dart';
import 'package:church_admin/src/features/user_management/application/password_reset_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SendPasswordResetButton extends ConsumerWidget {
  final String userId;
  final String email;

  const SendPasswordResetButton({
    required this.userId,
    required this.email,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BlocProvider(
      create: (_) => PasswordResetCubit(
        authRepository: ref.read(authRepositoryProvider),
        analyticsService: AnalyticsService.I,
        loggingService: LoggingService.I,
      ),
      child: BlocConsumer<PasswordResetCubit, PasswordResetState>(
        listener: _listenToPasswordResetState,
        builder: (context, _) => ListTile(
          key: SendPasswordResetButtonKeys.self,
          title: FilledButton.tonalIcon(
            style: Theme.of(context).filledTonalButtonStyleWorkaround,
            icon: const Icon(Symbols.lock_reset),
            label: Text(
              Translations.of(context).userManagement.passwordReset.button,
            ),
            onPressed: () => _confirmAndSend(context),
          ),
        ),
      ),
    );
  }

  void _listenToPasswordResetState(
    BuildContext _,
    PasswordResetState state,
  ) {
    final isolatedEmail = '${Unicode.LRI}$email${Unicode.PDI}';

    switch (state) {
      case PasswordResetIdle():
      case PasswordResetSending():
        return;

      case PasswordResetSent():
        scaffoldMessenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                t.userManagement.passwordReset.sent(email: isolatedEmail),
              ),
              duration: const Duration(seconds: 3),
            ),
          );

      case PasswordResetFailed():
        scaffoldMessenger?.showErrorSnackBar(
          t.userManagement.passwordReset.failed,
        );
    }
  }

  Future<void> _confirmAndSend(BuildContext context) async {
    final texts = Translations.of(context).userManagement;
    final isolatedEmail = '${Unicode.LRI}$email${Unicode.PDI}';
    final cubit = context.read<PasswordResetCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.passwordReset.confirmTitle,
        explanation: texts.passwordReset.confirmExplanation(
          email: isolatedEmail,
        ),
        confirmLabel: texts.passwordReset.confirm,
      ),
    );

    if (!(confirmed ?? false)) return;

    await cubit.sendPasswordResetEmail(email, userId: userId);
  }
}

abstract final class SendPasswordResetButtonKeys extends WidgetKeys {
  static const Key self = ValueKey((SendPasswordResetButtonKeys, #self));
}
