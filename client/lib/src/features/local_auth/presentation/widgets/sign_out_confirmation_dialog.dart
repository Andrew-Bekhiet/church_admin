import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:material_ui/material_ui.dart';

class SignOutConfirmationDialog extends StatelessWidget {
  const SignOutConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).localAuth;

    return SessionReplayUnmask(
      child: ConfirmationDialog(
        title: texts.signOutConfirmation.title,
        explanation: texts.signOutConfirmation.explanation,
        confirmLabel: texts.signOutConfirmation.confirmLabel,
        isDestructive: true,
      ),
    );
  }
}
