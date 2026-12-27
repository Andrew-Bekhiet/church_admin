import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:material_ui/material_ui.dart';

class MoveOutOfSightConfirmationDialog extends StatelessWidget {
  const MoveOutOfSightConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;

    return ConfirmationDialog(
      title: texts.moveOutOfSightDialog.title,
      explanation: texts.moveOutOfSightDialog.explanation,
      confirmLabel: texts.moveOutOfSightDialog.confirm,
    );
  }
}
